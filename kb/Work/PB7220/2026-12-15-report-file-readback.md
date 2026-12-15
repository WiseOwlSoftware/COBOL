# PB7220 decision: a test that reads a report file back byte by byte is not portable

# A test whose expected output depends on the bytes of a report file read back through another file connector is not portable

**The question.** Some 2002 tests write a report file with the report writer, close it, reopen the same file name through a second
file connector (a sequential or line-sequential file) and DISPLAY or compare the records they read. Is the content they read fixed
by the standard, or the implementor's?

**The text.** §2002:13.3.4.3 GR4: "The report writer logical record structure of the file associated with file-name-1 is defined
by the implementor." A report file is written under the control of the report writer control system and, by §2002:13.3.4.2 SR8, may be
referenced in the procedure division only by USE, CLOSE and OPEN OUTPUT or EXTEND; the standard gives no statement that reads it.
The characters of a printed line, their columns and order, are fixed by the report clauses (COLUMN, LINE, CODE, SOURCE, SUM); what is
not fixed is how those lines are framed in the file: the line terminator, how a page advance is recorded, the record length, trailing
blanks, and the representation of a national character or an unseparated sign.

**The decision.** The reader of a report file sees the implementor's framing, so a test whose expected output is the bytes or the
records that a read-back returns depends on an implementor-defined element and is not portable. At 2002 such a test is withdrawn
from the 2002 suite: a test accepted only at 2002 is `portable: unverified` with a `NOT PORTABLE:` line citing §2002:13.3.4.3 GR4; a
test shared with other editions loses 2002 from its `accept` (it stays at the editions whose text it witnesses). The report-writer
behaviour such a test pins is witnessed by a test that displays what the report writer was given, not what it wrote.
Three flagged tests depend only on what the standard fixes (the CODE characters of §2002:13.16.12 and the SUM values) and keep their
place: pb5475_code_all_symbolic_character, pb5475_code_figurative_constant, pb482_sum_addend_written_reference_85.

**What a failure's cause means.** A second compiler's failure on such a test is recorded with the cause of WHY it failed (a refuser of
legal source, a wrong value in a line the standard fixes: gnucobol-nonconformance), the test's portability being a separate fact of
the test file; a test withdrawn leaves the 2002 population, so its record is dropped.

**The refuter's attack.** The refuter held the original ruling (non-portable-test for every read-back) half right: framing is the
implementor's, line content is not; 47 read-backs failed in cobc for a reason the standard fixes (it wrote nothing, crashed, or
filled a SUM wrong), so the cause there is nonconformance. Both are recorded as above.

**Sites:** `conformance-suite/cases/` (the withdrawn tests' headers), `conformance-suite/measurements/gnucobol/2002/` (their dropped records).
