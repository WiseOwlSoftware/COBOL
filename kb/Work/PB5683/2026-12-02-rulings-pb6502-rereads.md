# Rulings on the two disputed 1985 re-reads of branch worktree-wf_57dff069-506-3 (operator, 2026-12-02)

The re-read of the 11 rows PB6502's extraction moves (kb/Work PB6653): slices 1985-pb6502-a and -b, an Opus reader and an
Opus refuter each, against the compiler built at 8eab9d675a (`E:/COBOL-coord/scratch/reread-1985-pb6502`). Nine reads were
UPHELD. The refuters overturned two. This file rules on both.

## 1. 1985-GR-VIII.2.3.4-5 (RESERVE, relative files): CONFORMS, the overturn is not sustained
The refuter: `RESERVE 600000 AREAS` is refused at `--std 85` with COBOL2897 (limit 524287), and "the 1985 text gives
integer-1 no bound", so the limit's only authority would be §2023:4.2.15. The 1985 text has its own authority, which the
refuter did not read: §1985:I.1.7, "In general, Standard COBOL specifies no upper limit on such things as the number of
statements in a program and the number of operands permitted in certain statements. It is recognized that these limits
will vary from one implementation of Standard COBOL to another and may prevent the successful translation of some
programs that meet the requirements of Standard COBOL." (cite.py OK). A compile-time refusal past a stated implementation
limit is translation stopped by such a limit. The reader's CONFORMS stands. A probe under the limit (99999) compiles and runs.

## 2. 1985-SR-IX.2.7.3-4 (the prime record key within the minimum record size): PARTIAL, kb/Work PB6682
The refuter's repro (`probe-b-refute/src/r3f3.cob`) was re-run by the operator at 8eab9d675a. At `--std 85` it is accepted;
the WRITE of a 6-character record returns 00; the READ by its key returns 23. At `--std 2023` it is refused with COBOL0863.
SR4's "minimum record size specified for the file" is, for format 3, the RECORD clause's integer-4 (§1985:VII.3.8.4 GR14).
The 85 arm measures the minimum with every format 3 record sized at its maximum (GR15), while the WRITE writes each
record at its own size. So the rule is enforced for the reading the binder takes and not for the records the program
writes. PARTIAL (under-rejects, and the program gets a wrong answer with no diagnostic). The defect, its mechanism and its
fix are in kb/Work PB6682.
