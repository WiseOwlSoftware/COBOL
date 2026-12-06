## CodeWriter stops re-parsing its own output with Roslyn (PB6822)

CodeWriter wrote each statement's C# and then asked Roslyn's parser where the statement's first sequence point lies
(`ParsedPoint`: one `SyntaxFactory.ParseStatement` per line that the old `SimpleStatement` fast path did not take), and, at the end of
each statement that began with a constant local (`bool __sizeErrN = false;`, every 1985 arithmetic statement), parsed the statement's
whole text again (`Kept`). A gate-free measurement of the build at origin/main (`WO_T`-style counters in a scratch build, EmitBound
only): the 40-line program g85_f34_03 made 37 `ParsedPoint` calls (86 ms, 84 ms) and 3 `Kept` calls (28 ms, 23 ms) of a 275-312 ms
EmitCSharp phase; IX113A made 2714 and 265 (about 230 ms and 60 ms) of 590-674 ms.

Fix: the emitters write from a closed set of shapes, so `LexicalLine.TryRead` reads a line's point by the keyword it begins with,
the closing parenthesis of an if, while, switch, lock, using or for header, the first semicolon outside a string or character literal, a
declaration's name and whether its initializer is a literal (the droppable locals). It answers only a line whose shape it knows with
certainty and refuses the rest to the parser (lambda or switch arm before the point's end, interpolated, verbatim or raw string,
comment before the point's end, generic, array, nullable or pointer type, several declarators, a label, a continuation such as
`else if` or `} catch`, any other keyword). `LexicalLine.MayBeRead` settles a constant local that no line reads (the 1985 size-error
flag, only ever assigned) without a parse; any other mention of the name goes to the parser. `SimpleStatement` is deleted: its shapes
are a subset of the lexical reading. The remaining parses are the PERFORM n TIMES count local (read in the loop condition, so
the parser decides) and unusual shapes.

Proof: output is byte-identical (a differential of the emitted C# of two builds over 213 + 463 sampled conformance cases and NIST
programs, 120 + 227 of which reach C#: 0 differ), `CodeWriterTests` holds `LexicalLine` equal to the parser on 52 hand-written shapes, refuses 27 others,
refuses or equals it on the review's 318 adversarial lines and 18 statement probes (`Listing/Fixtures/LexicalLines.txt`, `LexicalKept.txt`), and equals
it on every lexically read line of 21 NIST programs' generated source, programs of every module. Review R1-1 found four shapes the first reading
answered otherwise (`default (long)` with a space, the range `1..2`, `T[ ] x`, and `p->f` read as an assignment of a local `f`): a number is now read
as C#'s lexer takes its token, `default (T)` as a default expression, `[ ]` as an array rank, and a name counts as assigned only where a statement,
an argument or a declared variable begins. Over the 112247 distinct lines of the differential's C# the reading answers 30878 (30873 before) and
differs from the parser on none.

Overlap: PB6821 (pb6821-perf) edits `CodeWriter.cs` (a `DeferBlock` added beside `Block`, one line in `Line`); this change edits
`PointOf`, `Kept` and deletes `SimpleStatement`, so the two merge cleanly except for neighbouring hunks.

After: EmitBound on the 40-line program 165-190 ms (was 275-312); on IX113A 320-385 ms (was 590-674), with `ParsedPoint` at 0 calls
and `Kept` at 128 (the PERFORM TIMES count local), whose parse now carries the first-use JIT of the parser that Roslyn's own
`ParseText` pays anyway. Whole-process CPU of `cobol.exe` (7 runs, host at full load) is within noise on the 40-line program (median
4109 ms before, 4141 after) and 12.5 s before, 11.8 s after on IX113A. Verdicts: `CodeWriterTests` 124 passed; Listing, SequencePoint,
Pdb and Snapshot unit tests 1170 passed; `gate.py --audits-only` GREEN.
