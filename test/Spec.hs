-- | Test suite for CakeMusic
module Main (main) where

import Test.Hspec
import Test.QuickCheck
import CakeMusic.Core hiding (frequency)
import qualified CakeMusic.Core as CM
import CakeMusic.Parser

main :: IO ()
main = hspec $ do
    describe "CakeMusic.Core" $ do
        describe "Note construction" $ do
            it "creates notes correctly" $ do
                let n = Note C 4
                n `shouldBe` Note C 4
                
            it "transposes notes correctly" $ do
                transpose 1 (Note C 4) `shouldBe` Note Cs 4
                transpose 12 (Note C 4) `shouldBe` Note C 5
                transpose (-1) (Note C 4) `shouldBe` Note B 3
                
        describe "Frequency calculation" $ do
            it "calculates A4 frequency correctly" $ do
                CM.frequency (Note A 4) `shouldBe` 440.0
                
            it "calculates octave relationships" $ do
                CM.frequency (Note A 5) `shouldBe` 880.0
                CM.frequency (Note A 3) `shouldBe` 220.0
                
    describe "CakeMusic.Parser" $ do
        describe "Note parsing" $ do
            it "parses simple notes" $ do
                parseMusic "C4/4" `shouldBe` Right (note C 4 Quarter)
                parseMusic "A#5/8" `shouldBe` Right (note As 5 Eighth)
                
            it "parses rests" $ do
                parseMusic "_/4" `shouldBe` Right (rest Quarter)
                
        describe "Sequence parsing" $ do
            it "parses note sequences" $ do
                let expected = sequenceMusic [note C 4 Quarter, note D 4 Quarter]
                parseMusic "[C4/4 D4/4]" `shouldBe` Right expected
                
        describe "Chord parsing" $ do
            it "parses chords" $ do
                let expected = chord [Note C 4, Note E 4, Note G 4] Quarter
                parseMusic "(C4 E4 G4)/4" `shouldBe` Right expected
