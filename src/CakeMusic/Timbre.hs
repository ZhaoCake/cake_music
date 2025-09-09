-- | Timbre and instrument definitions
module CakeMusic.Timbre (
    Timbre(..),
    Waveform(..),
    defaultTimbre,
    withTimbre,
    pianoTimbre,
    guitarTimbre,
    fluteTimbre,
    organTimbre
) where

import CakeMusic.Core

-- | Different waveform types for synthesis
data Waveform = Sine | Square | Sawtooth | Triangle
    deriving (Show, Eq)

-- | Timbre definition with waveform and envelope parameters
data Timbre = Timbre {
    timbreName :: String,
    timbreWaveform :: Waveform,
    timbreAttack :: Double,   -- Attack time in seconds
    timbreDecay :: Double,    -- Decay time in seconds  
    timbreSustain :: Double,  -- Sustain level (0-1)
    timbreRelease :: Double   -- Release time in seconds
} deriving (Show, Eq)

-- | Default timbre (simple sine wave)
defaultTimbre :: Timbre
defaultTimbre = Timbre {
    timbreName = "Default",
    timbreWaveform = Sine,
    timbreAttack = 0.01,
    timbreDecay = 0.1,
    timbreSustain = 0.7,
    timbreRelease = 0.3
}

-- | Piano-like timbre
pianoTimbre :: Timbre
pianoTimbre = Timbre {
    timbreName = "Piano",
    timbreWaveform = Sine,
    timbreAttack = 0.01,
    timbreDecay = 0.3,
    timbreSustain = 0.3,
    timbreRelease = 1.0
}

-- | Guitar-like timbre
guitarTimbre :: Timbre
guitarTimbre = Timbre {
    timbreName = "Guitar",
    timbreWaveform = Sawtooth,
    timbreAttack = 0.01,
    timbreDecay = 0.2,
    timbreSustain = 0.6,
    timbreRelease = 0.5
}

-- | Flute-like timbre
fluteTimbre :: Timbre
fluteTimbre = Timbre {
    timbreName = "Flute",
    timbreWaveform = Sine,
    timbreAttack = 0.1,
    timbreDecay = 0.1,
    timbreSustain = 0.8,
    timbreRelease = 0.2
}

-- | Organ-like timbre
organTimbre :: Timbre
organTimbre = Timbre {
    timbreName = "Organ",
    timbreWaveform = Square,
    timbreAttack = 0.01,
    timbreDecay = 0.0,
    timbreSustain = 1.0,
    timbreRelease = 0.1
}

-- | Apply timbre to music (placeholder for future implementation)
withTimbre :: Timbre -> Music -> Music
withTimbre _ music = music  -- TODO: Implement timbre application
