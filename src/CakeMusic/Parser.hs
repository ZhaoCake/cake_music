-- | Parser for CakeMusic text-based notation
module CakeMusic.Parser (
    parseMusic,
    parseMusicFile,
    parseMusicString
) where

import Text.Parsec
import Text.Parsec.String (Parser)
import Control.Monad (void)

import CakeMusic.Core

-- | Parse music from a file
parseMusicFile :: FilePath -> IO (Either ParseError Music)
parseMusicFile filepath = do
    content <- readFile filepath
    return $ parseMusicString content

-- | Parse music from a string
parseMusicString :: String -> Either ParseError Music
parseMusicString = parse musicParser ""

-- | Main parser for music expressions
parseMusic :: String -> Either ParseError Music
parseMusic = parseMusicString

-- | Parser for complete music expression
musicParser :: Parser Music
musicParser = do
    spaces
    music <- musicExpr
    spaces
    eof
    return music

-- | Parse a music expression
musicExpr :: Parser Music
musicExpr = choice [
    sequenceExpr,
    parallelExpr,
    tempoExpr,
    timeSigExpr,
    simpleExpr
    ]

-- | Parse sequential composition: [note1 note2 note3]
sequenceExpr :: Parser Music
sequenceExpr = do
    _ <- char '['
    spaces
    notes <- many (simpleExpr <* spaces)
    _ <- char ']'
    return $ sequenceMusic notes

-- | Parse parallel composition: {note1 note2 note3}
parallelExpr :: Parser Music
parallelExpr = do
    _ <- char '{'
    spaces
    notes <- many (musicExpr <* spaces)
    _ <- char '}'
    return $ parallel notes

-- | Parse tempo directive: tempo(120) music
tempoExpr :: Parser Music
tempoExpr = do
    _ <- string "tempo"
    _ <- char '('
    bpm <- read <$> many1 digit
    _ <- char ')'
    spaces1
    music <- musicExpr
    return $ tempo bpm music

-- | Parse time signature: timesig(4/4) music
timeSigExpr :: Parser Music
timeSigExpr = do
    _ <- string "timesig"
    _ <- char '('
    num <- read <$> many1 digit
    _ <- char '/'
    den <- read <$> many1 digit
    _ <- char ')'
    spaces1
    music <- musicExpr
    return $ timeSignature num den music

-- | Parse simple expressions (notes, rests, chords)
simpleExpr :: Parser Music
simpleExpr = choice [
    chordExpr,
    noteExpr,
    restExpr
    ]

-- | Parse a single note: C4/4 (pitch, octave, duration)
noteExpr :: Parser Music
noteExpr = do
    pitch <- pitchParser
    octave <- read <$> many1 digit
    _ <- char '/'
    dur <- durationParser
    return $ note pitch octave dur

-- | Parse a rest: _/4
restExpr :: Parser Music
restExpr = do
    _ <- char '_'
    _ <- char '/'
    dur <- durationParser
    return $ rest dur

-- | Parse a chord: (C4 E4 G4)/4
chordExpr :: Parser Music
chordExpr = do
    _ <- char '('
    notes <- noteSpec `sepBy1` spaces1
    _ <- char ')'
    _ <- char '/'
    dur <- durationParser
    return $ chord notes dur
  where
    noteSpec = do
        pitch <- pitchParser
        octave <- read <$> many1 digit
        return $ Note pitch octave

-- | Parse pitch names (C, C#, Db, etc.)
pitchParser :: Parser Pitch
pitchParser = choice [
    Cs <$ try (string "C#"),
    Cs <$ try (string "Db"),
    C <$ try (string "C"),
    Ds <$ try (string "D#"),
    Ds <$ try (string "Eb"),
    D <$ try (string "D"),
    E <$ try (string "E"),
    Fs <$ try (string "F#"),
    Fs <$ try (string "Gb"),
    F <$ try (string "F"),
    Gs <$ try (string "G#"),
    Gs <$ try (string "Ab"),
    G <$ try (string "G"),
    As <$ try (string "A#"),
    As <$ try (string "Bb"),
    A <$ try (string "A"),
    B <$ try (string "B")
    ]

-- | Parse duration values
durationParser :: Parser Duration
durationParser = choice [
    Whole <$ string "1",
    DottedHalf <$ try (string "2."),
    Half <$ string "2",
    DottedQuarter <$ try (string "4."),
    Quarter <$ string "4",
    DottedEighth <$ try (string "8."),
    Eighth <$ string "8",
    Sixteenth <$ string "16",
    Thirtysecond <$ string "32"
    ]

-- | Parse one or more whitespace characters (including newlines)
spaces1 :: Parser ()
spaces1 = void $ many1 (oneOf " \t\n\r")
