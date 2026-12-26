# Luup

A simple one-track looper: a [CLAP](https://github.com/free-audio/clap) audio effect written in
[Blood](https://github.com/anomalyco/blood).

| Parameter | Range | Default | |
|---|---|---|---|
| Active | Off / On | Off | On records. Off loops what was recorded, starting on the very next sample |
| Reset deadline | 0 to 1000 ms | 150 ms | Turning Active on and off again faster than this is a reset: the recording is cleared |
| Release | 0 to 10000 ms | 500 ms | How long the loop takes to fade out after a reset |

- The output is only the loop. The live input is recorded but never passed through.
- With a loop playing, turning Active on records a new one. The old loop plays on until the reset
  deadline, when Luup knows it's not a reset, and is then replaced.
- A 3 ms crossfade at the start of the loop prevents clicks. It doesn't change the loop's length.
- A recording can last 5 minutes. After that it starts looping by itself.
- Projects save the parameters, not the recording. If Active was saved as on, recording starts when
  the project opens.

## Build

For macOS 15+ on Apple silicon, with Blood 0.0.24 and the Xcode Command Line Tools:

```sh
./build.sh           # build/Luup.clap
./build.sh install   # also copies it to ~/Library/Audio/Plug-Ins/CLAP
blood test
```

`src/engine.blood` is the looper, `src/params.blood` the parameters, and `src/clap.blood` and
`src/plugin.blood` the CLAP side. `native/entry.c` holds the one struct that Blood can't export.
