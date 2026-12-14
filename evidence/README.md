# Did Codex actually write the bits?

I kept the binary instructions from the Codex tool calls so you can compare them with [the program](../film.bits). You can do this without running the movie.

## Try one by hand

Here’s the first instruction as it appeared in tool call 124.

```text
1101000101 010000000000 11111 11111
```

Remove the spaces and group the digits into bytes. Apple silicon stores the least significant byte first, so reverse the order of the four bytes. Keep the bits inside each byte in place.

```text
Instruction    11010001 01010000 00000011 11111111
In the file    11111111 00000011 01010000 11010001
```

That second row matches [line 1,025 of film.bits](../film.bits#L1025). The first 1,024 lines hold the executable header and data.

## Check the rest

From the root of the repo, run this on macOS or Linux.

```sh
awk -f evidence/check.awk film.bits evidence/matches.csv
```

The [checker](check.awk) reads the [CSV](matches.csv), applies the two recorded edits, reverses the bytes and compares each result with the corresponding line of `film.bits`. It also checks that each position appears exactly once.

| Code section | Lines in film.bits | Full word in a call | Edited later |
| --- | ---: | ---: | ---: |
| Program entry | 1,025–1,045 | 21 | 0 |
| Soundtrack and movie assembly | 2,049–2,285 | 237 | 0 |
| Drawing and JPEG encoding | 4,097–5,263 | 1,166 | 1 |
| Speech synthesis | 8,193–8,560 | 367 | 1 |
| **Total** | **1,793 positions** | **1,791** | **2** |

Some instructions repeat. Those 1,793 positions contain **1,437 distinct values**. The check covers the four code sections. The file also contains scene descriptions, sound settings, other data and padding.

### Where the matches came from

I searched the inputs to 362 Codex `exec` calls through the final film delivery. For each 32-bit value I kept the first matching binary string I found after ignoring spaces and skipping lines marked for deletion. Call numbers count from one. Times are UTC.

Two instructions changed a few bits during debugging. For [line 4,456](../film.bits#L4456), call 209 changed a field from call 197. For [line 8,401](../film.bits#L8401), call 330 changed a field from call 325. The CSV includes the original strings and both replacements. If you open it in a spreadsheet, import the bit columns as text to preserve leading zeros.

**What you can verify** is that the published excerpts reproduce the instructions. A match alone can’t tell you which occurrence supplied a repeated word or how the model arrived at it. The excerpts and usage totals come from my local session records. I’ve kept the full chat private.

## How many tokens did it take?

These are cumulative Codex usage counters for the same chat on December 14, 2026. The second row includes the first.

| Checkpoint (UTC) | Input | Of which cached | Output | Total |
| --- | ---: | ---: | ---: | ---: |
| Final film · 08:16:55 | 49,077,720 | 48,493,092 | 188,640 | 49,266,360 |
| GitHub release · 08:31:34 | 52,586,321 | 51,982,176 | 196,463 | 52,782,784 |

The large input count includes earlier context read over and over. Output includes replies, tool calls, reasoning tokens and revisions. A token can contain several digits, so these totals don’t tell us how many tokens went into the binary strings alone.

## From bits to a movie

The source has 12,292 rows of 32 bits. That’s **393,344 bits**, or **49,168 bytes** once packed, before signing. During development, shell commands reused blocks, arranged bytes and filled gaps with zeros. The [render script](../render.sh) packs and signs the finished program. The Mac runs it to draw the frames and synthesize the audio.

I ran the script on an M2 Max and compared the result with the [released movie](https://github.com/ozanyurtsever/the-third-note/releases/tag/v1.0). All 2,038,041,572 bytes matched. You can check your own copies with `shasum -a 256 film.bits The-Third-Note.mov`.

```text
7bf88c25708163eabb869d61248ec97b9a12665a543c151bd75577ede4871a4d  film.bits
8baf9336d10f4edbec546202a00686f9c4f69e020404b1cddf30575b1be30495  The-Third-Note.mov
```
