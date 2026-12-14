# The Third Note

I wanted to see if Codex could make a ten-minute movie by writing machine code directly in ones and zeros. Even assembly was off the table.

The packed program is about **48 KB**. Run it and you get a **2 GB movie**, voices and all.

[![A man on a city street looks through a gap between buildings into the valley he came from](portal.jpg)](https://github.com/ozanyurtsever/the-third-note/releases/tag/v1.0)

**[Download the film](https://github.com/ozanyurtsever/the-third-note/releases/download/v1.0/The-Third-Note.mov)** · 10 minutes · 1920 × 840 · QuickTime MOV · 2.04 GB

A father and his daughter have a way of finding each other in the dark. Two notes mean “hide.” Three mean “I’m here.” One night he follows her voice through a crack in the rock and ends up on a city street, 100,000 years from home.

## What’s in those 48 KB?

Open [film.bits](film.bits) and you’ll see 12,292 lines of zeros and ones. Every line holds four bytes. Packed together, they make a Mac executable with the drawing code, scene descriptions, music and speech synthesizer inside. The picture above is a frame from the finished film.

The voice took a few tries. At first I could tell someone was talking, but I had no idea what they were saying. It still sounds pretty robotic. My favorite part is that the same little sequence of sounds that tells the synthesizer how to say “Papa?” also tells the character when to open her mouth.

If you want to poke around, the program starts on [line 1,025](film.bits#L1025), the drawing code on [line 4,097](film.bits#L4097) and the voice synthesizer on [line 8,193](film.bits#L8193).

Curious whether Codex actually wrote those bits? [See the tool call excerpts and token counts](evidence/README.md). You can check all 1,793 instruction positions without running the movie.

## Render it yourself

You’ll need an **Apple silicon Mac** and about **5 GB of free space**. I tested this on an M2 Max running macOS 15.7.7.

```sh
git clone https://github.com/ozanyurtsever/the-third-note.git
cd the-third-note
./render.sh
open The-Third-Note.mov
```

[render.sh](render.sh) packs the bits with `xxd`, signs the executable locally with `codesign` and runs it. Ten copies each draw one minute of the film. A final pass generates the soundtrack and writes all 12,000 frames into the movie.

I used FFmpeg to inspect the results and pull out the still above. You don’t need it to render the film.
