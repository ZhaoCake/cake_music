-- | Core music data types and basic operations
module CakeMusic.Core (
    -- * Basic Music Types
    Pitch(..), Octave, Note(..), Duration(..), 
    -- * Music Structure
    Music(..), note, rest, chord, sequenceMusic, parallel,
    -- * Timing
    Tempo(..), TimeSignature(..), tempo, timeSignature,
    -- * Utilities
    transpose, duration, frequency
) where

import Data.Ratio (Ratio)

-- | Musical pitches in the chromatic scale
data Pitch = C | Cs | D | Ds | E | F | Fs | G | Gs | A | As | B
    deriving (Show, Eq, Ord, Enum, Bounded)

-- | Octave number (typically 0-9, where 4 is middle octave)
type Octave = Int

-- | A musical note with pitch and octave
data Note = Note Pitch Octave
    deriving (Show, Eq, Ord)

-- | Duration values as rational numbers (whole note = 1)
data Duration = 
    Whole | Half | Quarter | Eighth | Sixteenth | Thirtysecond |
    DottedHalf | DottedQuarter | DottedEighth |
    Custom (Ratio Int)
    deriving (Show, Eq)

-- | Music structure using a recursive data type
data Music = 
    Rest Duration                    -- ^ Rest for given duration
    | Tone Note Duration             -- ^ Single note
    | Chord [Note] Duration          -- ^ Multiple notes played simultaneously
    | Sequence [Music]               -- ^ Sequential composition
    | Parallel [Music]               -- ^ Parallel composition (harmony)
    | Tempo Tempo Music              -- ^ Apply tempo to music
    | TimeSig TimeSignature Music    -- ^ Apply time signature
    deriving (Show, Eq)

-- | Tempo specification
data Tempo = BPM Int
    deriving (Show, Eq)

-- | Time signature (numerator, denominator)
data TimeSignature = TimeSignature Int Int
    deriving (Show, Eq)

-- * Smart Constructors

-- | Create a single note
note :: Pitch -> Octave -> Duration -> Music
note p o d = Tone (Note p o) d

-- | Create a rest
rest :: Duration -> Music
rest = Rest

-- | Create a chord from multiple notes
chord :: [Note] -> Duration -> Music
chord notes dur = Chord notes dur

-- | Sequential composition of music
sequenceMusic :: [Music] -> Music
sequenceMusic = Sequence

-- | Parallel composition of music
parallel :: [Music] -> Music
parallel = Parallel

-- | Apply tempo to music
tempo :: Int -> Music -> Music
tempo bpm = Tempo (BPM bpm)

-- | Apply time signature to music
timeSignature :: Int -> Int -> Music -> Music
timeSignature num den = TimeSig (TimeSignature num den)

-- * Utility Functions

-- | Transpose a note by semitones
transpose :: Int -> Note -> Note
transpose semitones (Note pitch octave) = 
    let pitchNum = fromEnum pitch + semitones
        newOctave = octave + pitchNum `div` 12
        newPitch = toEnum (pitchNum `mod` 12)
    in Note newPitch newOctave

-- | Get duration as rational number
duration :: Duration -> Ratio Int
duration Whole = 1
duration Half = 1/2  
duration Quarter = 1/4
duration Eighth = 1/8
duration Sixteenth = 1/16
duration Thirtysecond = 1/32
duration DottedHalf = 3/4
duration DottedQuarter = 3/8
duration DottedEighth = 3/16
duration (Custom r) = r

-- | Convert note to frequency in Hz
frequency :: Note -> Double
frequency (Note pitch octave) = 
    let a4 = 440.0  -- A4 = 440 Hz
        semitones = fromIntegral $ (octave - 4) * 12 + fromEnum pitch - fromEnum A
    in a4 * (2 ** (semitones / 12))
