-- | Audio synthesis and waveform generation
module CakeMusic.Synthesis (
    renderToWav,
    synthesize,
    Waveform(..),
    generateWave
) where

import qualified Data.Vector.Storable as V
import Data.Int (Int16)
import Data.Word (Word8, Word16, Word32)
import qualified Data.ByteString.Lazy as B
import qualified Data.ByteString.Char8 as C8
import Data.Binary.Put
import System.IO

import CakeMusic.Core
import CakeMusic.Timbre

-- | Sample rate for audio generation
sampleRate :: Int
sampleRate = 44100

-- | Render music to WAV file
renderToWav :: FilePath -> Music -> IO ()
renderToWav filepath music = do
    let samples = synthesize music
    writeWavFile filepath samples

-- | Synthesize music to audio samples
synthesize :: Music -> V.Vector Double
synthesize music = synthesizeWithTimbre music defaultTimbre

-- | Synthesize music with specific timbre
synthesizeWithTimbre :: Music -> Timbre -> V.Vector Double
synthesizeWithTimbre music timbre = 
    case music of
        Rest dur -> 
            let samples = durationToSamples dur
            in V.replicate samples 0.0
            
        Tone note dur ->
            let freq = frequency note
                samples = durationToSamples dur
            in generateWave (timbreWaveform timbre) freq samples
            
        Chord notes dur ->
            let samples = durationToSamples dur
                waves = map (\note -> generateWave (timbreWaveform timbre) (frequency note) samples) notes
                mixed = V.zipWith (+) (head waves) (foldl1 (V.zipWith (+)) (tail waves))
            in V.map (/ fromIntegral (length notes)) mixed
            
        Sequence musicList ->
            V.concat $ map (`synthesizeWithTimbre` timbre) musicList
            
        Parallel musicList ->
            let synthList = map (`synthesizeWithTimbre` timbre) musicList
                maxLength = maximum $ map V.length synthList
                padded = map (padVector maxLength) synthList
            in foldl1 (V.zipWith (+)) padded
            
        Tempo (BPM bpm) innerMusic ->
            -- TODO: Implement tempo scaling
            synthesizeWithTimbre innerMusic timbre
            
        TimeSig _ innerMusic ->
            -- Time signature doesn't affect synthesis directly
            synthesizeWithTimbre innerMusic timbre

-- | Generate waveform samples
generateWave :: Waveform -> Double -> Int -> V.Vector Double
generateWave waveform freq numSamples = 
    V.generate numSamples $ \i ->
        let t = fromIntegral i / fromIntegral sampleRate
            phase = 2 * pi * freq * t
        in case waveform of
            Sine -> sin phase
            Square -> if sin phase >= 0 then 1.0 else -1.0
            Sawtooth -> 2 * (freq * t - fromIntegral (floor (freq * t + 0.5)))
            Triangle -> 2 / pi * asin (sin phase)

-- | Convert duration to number of samples (assuming 120 BPM for now)
durationToSamples :: Duration -> Int
durationToSamples dur = 
    let beatLength = 60.0 / 120.0  -- seconds per beat at 120 BPM
        durInBeats = fromRational $ toRational (duration dur) * 4  -- convert to beats (quarter note = 1 beat)
        durationSeconds = durInBeats * beatLength
    in round (durationSeconds * fromIntegral sampleRate)

-- | Pad vector to specified length with zeros
padVector :: Int -> V.Vector Double -> V.Vector Double
padVector targetLength vec 
    | V.length vec >= targetLength = vec
    | otherwise = vec V.++ V.replicate (targetLength - V.length vec) 0.0

-- | Write samples to WAV file
writeWavFile :: FilePath -> V.Vector Double -> IO ()
writeWavFile filepath samples = do
    let numSamples = V.length samples
        wavData = runPut $ do
            -- WAV header
            putByteString (C8.pack "RIFF")
            putWord32le $ fromIntegral (36 + numSamples * 2)
            putByteString (C8.pack "WAVE")
            
            -- Format chunk
            putByteString (C8.pack "fmt ")
            putWord32le 16  -- chunk size
            putWord16le 1   -- PCM format
            putWord16le 1   -- mono
            putWord32le (fromIntegral sampleRate)
            putWord32le (fromIntegral sampleRate * 2)
            putWord16le 2   -- block align
            putWord16le 16  -- bits per sample
            
            -- Data chunk
            putByteString (C8.pack "data")
            putWord32le $ fromIntegral (numSamples * 2)
            
            -- Sample data (convert to 16-bit PCM)
            V.mapM_ (putWord16le . doubleToInt16) samples
            
    B.writeFile filepath wavData

-- | Convert double sample to 16-bit signed integer
doubleToInt16 :: Double -> Word16
doubleToInt16 x = fromIntegral $ max (-32768) $ min 32767 $ round (x * 32767)
