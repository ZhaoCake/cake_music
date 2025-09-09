-- | CakeMusic: A Haskell DSL for Music Composition and Audio Generation
-- 
-- This module provides the main interface for the CakeMusic DSL.
-- It allows users to compose music using text-based notation and generate audio.
--
-- Example usage:
-- @
-- import CakeMusic
-- 
-- composition = sequence_ [
--   note C 4 Quarter,
--   note D 4 Quarter,
--   note E 4 Quarter,
--   note F 4 Quarter
-- ]
-- 
-- main = renderToWav "output.wav" composition
-- @

module CakeMusic (
    -- * Core Music Types
    Note(..), Pitch(..), Duration(..), Octave,
    -- * Music Composition
    Music, note, rest, chord, sequenceMusic, parallel,
    -- * Timing and Rhythm
    tempo, timeSignature,
    -- * Timbres and Instruments
    Timbre(..), withTimbre, loadSample,
    -- * Parsing
    parseMusic, parseMusicFile,
    -- * Audio Export
    renderToWav, renderToMidi,
    -- * Re-exports
    module CakeMusic.Core
) where

import CakeMusic.Core
import CakeMusic.Parser (parseMusic, parseMusicFile)
import CakeMusic.Synthesis (renderToWav)
import CakeMusic.Export (renderToMidi)
import CakeMusic.Timbre (Timbre(..), withTimbre)
import CakeMusic.Samples (loadSample)
