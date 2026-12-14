# Compare the binary excerpts with the four code sections of film.bits.
function section(name, first, count,    i) {
    for (i = first; i < first + count; i++) expected[i] = name
}

function fail(message) {
    print FILENAME " line " FNR ": " message > "/dev/stderr"
    failed = 1
    exit 1
}

BEGIN {
    FS = ","
    section("entry", 1025, 21)
    section("join", 2049, 237)
    section("cinema", 4097, 1167)
    section("voice", 8193, 368)
}

NR == FNR {
    if (length($0) != 32 || $0 ~ /[^01]/) fail("expected 32 bits")
    film[FNR] = $0
    next
}

# This extract has no quoted fields or embedded commas.
FNR == 1 {
    if ($1 != "film_bits_line" || NF != 12) fail("unexpected header")
    next
}

{
    line = $1
    if (NF != 12 || !(line in expected) || expected[line] != $2) fail("unexpected position")
    if (seen[line]++) fail("duplicate position")
    word = $8
    if ($5 == "field edit") {
        if ($11 !~ /^[01 ]+$/ || $12 !~ /^[01 ]+$/ || !sub($11, $12, word)) fail("bad edit")
        edits++
    } else if ($5 != "literal") fail("unknown match type")
    gsub(/ /, "", word)
    # Prefix bit strings so awk never compares them as rounded decimal numbers.
    if (length(word) != 32 || word ~ /[^01]/ || "b" word != "b" $4) fail("wrong instruction")
    bytes = ""
    for (i = 25; i >= 1; i -= 8) bytes = bytes substr(word, i, 8)
    if ("b" bytes != "b" $3 || "b" bytes != "b" film[line]) fail("mismatch at film.bits line " line)
    distinct["b" word] = 1
    positions++
}

END {
    if (failed) exit 1
    for (line in expected) if (!seen[line]) fail("missing position " line)
    for (word in distinct) count++
    printf "%d positions match (%d distinct words, %d field edits).\n", positions, count, edits
}
