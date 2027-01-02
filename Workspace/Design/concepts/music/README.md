# Music for No Way Back

`no_way_back.ogg` is a sample of our own version of Mozart's Symphony No. 25 in G minor, K. 183: the last part of the first movement, from two bars before the main theme returns to the final chord. It is an idea for the [epic card](../../14-first-epic-cards.md) and **not in the game**.

One round takes 2:35. The sample then starts the second round and fades out, as it would at dawn.

## Sources and licences

| What | From | Licence |
|---|---|---|
| The notes | [Mutopia](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=1380), typeset by Stelios Samelis from the 1880 edition | Public domain |
| The sound of the orchestra | [MuseScore General](https://ftp.osuosl.org/pub/musescore/soundfont/MuseScore_General/) | MIT, with the credits below |

Ours: the tremolos, the double basses and the bassoon under the cellos, the accents and the mix. The speed, 155 beats a minute, is that of the recording the owner likes. No sound of that recording is in this file.

Credits for the samples, which must stay with the music:

- FluidR3 (original version) by Frank Wen, Copyright (c) 2000-02
- Mono conversion (FluidR3Mono) by Michael Cowgill, Copyright (c) 2014-17
- Adaptation for MuseScore_General.sf2 by S. Christian Collins, Copyright (c) 2018-19
- Temple Blocks by Ethan Winer, Copyright (c) 2002; Drumline Cymbals by Michael Schorsch, Copyright (c) 2016

> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software. THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

## Make it again

1. In an empty folder outside the repository, put Mutopia's `Symphony25_1.mid` in `midi/` and its unpacked `Symphony25_1-lys` folder in `lys/`. Install the Python package `mido`.
2. There, run `python make_music.py <folder of mido>`. It writes `ours.mid`. Speed, loudness and instruments are at the top of the script and in its tables.
3. Render it with [FluidSynth](https://github.com/FluidSynth/fluidsynth/releases): `fluidsynth -ni -g 0.5 -r 44100 -o synth.midi-bank-select=gs -o synth.reverb.room-size=0.75 -o synth.reverb.level=0.55 -o synth.reverb.width=0.9 -o synth.reverb.damp=0.35 -o synth.polyphony=512 -F ours.wav MuseScore_General.sf2 ours.mid`
4. Mix it with ffmpeg: `ffmpeg -i ours.wav -af "atrim=0:184.8,highpass=f=35,equalizer=f=90:t=q:w=1:g=3,equalizer=f=3500:t=q:w=1:g=-2,acompressor=threshold=-20dB:ratio=2:attack=20:release=250,loudnorm=I=-16:TP=-1.5:LRA=11,afade=t=in:d=2,afade=t=out:st=180.8:d=4" -ar 44100 -c:a libvorbis -q:a 5 no_way_back.ogg`
