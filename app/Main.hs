-- | Main executable for CakeMusic
module Main (main) where

import System.Environment (getArgs)
import System.Exit (exitFailure)
import Options.Applicative
import CakeMusic

-- | Command line options
data Options = Options
    { optInput :: String
    , optOutput :: String
    , optFormat :: String
    } deriving (Show)

-- | Option parser
options :: Parser Options
options = Options
    <$> strOption
        ( long "input"
       <> short 'i'
       <> metavar "FILE"
       <> help "Input music file" )
    <*> strOption
        ( long "output"
       <> short 'o'
       <> metavar "FILE"
       <> help "Output audio file" )
    <*> strOption
        ( long "format"
       <> short 'f'
       <> value "wav"
       <> metavar "FORMAT"
       <> help "Output format (wav, midi)" )

-- | Main program
main :: IO ()
main = do
    opts <- execParser $ info (options <**> helper)
        ( fullDesc
       <> progDesc "Compile CakeMusic notation to audio"
       <> header "cakemusic - A Haskell DSL for music composition" )
    
    -- Parse input file
    result <- parseMusicFile (optInput opts)
    case result of
        Left err -> do
            putStrLn $ "Parse error: " ++ show err
            exitFailure
        Right music -> do
            putStrLn $ "Successfully parsed music from " ++ optInput opts
            
            -- Render output
            case optFormat opts of
                "wav" -> do
                    putStrLn $ "Rendering to WAV: " ++ optOutput opts
                    renderToWav (optOutput opts) music
                    putStrLn "Done!"
                "midi" -> do
                    putStrLn $ "Rendering to MIDI: " ++ optOutput opts  
                    renderToMidi (optOutput opts) music
                    putStrLn "Done!"
                _ -> do
                    putStrLn $ "Unsupported format: " ++ optFormat opts
                    exitFailure
