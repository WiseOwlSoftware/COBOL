# PB6712: the 85 run-time messages re-probed, and the ratchet's 280 lines classified (2026-12-08)

This file stands beside the note (CLAUDE.md rule 8). Wave 20262381 group D re-probed the note's open half on b139d441aa.

**Re-probe.** Nine COBOL-85 programs aimed at run-time messages a 1985 program can reach (a subscript out of range, a
recursive CALL, a zero divisor with no SIZE ERROR phrase, CANCEL of an active program, a CALL with fewer and with more
arguments than the called program's USING, invalid data in a numeric item, a CALL of an identifier naming no program, a
RELEASE outside an input procedure; probes in `E:/COBOL-coord/scratch/w20262381d/p85/`, runs under `.../runs/`). None
prints a §2023 citation: the recursive CALL cites §1985:X.5.2.4 GR15, the missing program §1985:X.5.2.4 GR3, the RELEASE is
refused at compile time citing §1985:XI.4.2.3 SR2, and the rest print no message at all.

**The 280 ratchet lines, by shape** (`E:/COBOL-coord/scratch/w20262381d/classify.py`, a line classed by the five lines that
end at it): 87 are an argument to a checking-gated raise (`ExceptionState.*Error`, which goes through `FatalIfEnabled` or
`NonfatalIfEnabled`; COBOL-85 cannot enable checking, so none of them is printed at 85); 33 are an internal invariant (`throw new
InvalidOperationException` and its kin, reached only by a compiler defect); 160 are neither. Of the 160, most name a construct
COBOL-85 lacks (OO, the 2002 and later intrinsic functions, locales, the .NET host landing, dynamic-capacity tables, APPLY
COMMIT), and the numeric ones (`CobolDec`, `CobolNum`, `CobolFloat`, `CobolBig`) build a `CobolSizeError` that the statement
consumes (its ON SIZE ERROR phrase or the undefined result) without printing it, as the zero-divisor probe shows.

**Still open (why `half` stays):** the ratchet still counts 280; reading each of the 160 to prove it unreachable at 85, or
moving it to `ExceptionState.EditionRule`, is the remaining work. A structural cut would let the ratchet skip a line that
feeds a checking-gated raise, which needs an exact, not a five-line, test of that shape.
