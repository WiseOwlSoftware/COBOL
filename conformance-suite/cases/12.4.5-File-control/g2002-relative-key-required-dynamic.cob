*>--- conformance-case
*> id: g2002-relative-key-required-dynamic
*> rules: [SR-12.4.5.2-10, 2014-SR-12.4.4.2-10, 2002-SR-12.3.4.2-11]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: g2002-relative-key-required-dynamic-control
*> source-format: free
*>---
*> §2023:12.4.5.2 SR10 - "The RELATIVE clause shall be specified if the DYNAMIC or RANDOM phrase of
*> the ACCESS clause is specified": the entry specifies the DYNAMIC phrase and no RELATIVE KEY
*> clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. P699LKRB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "P699LKRB.dat" *> <<
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC.
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(8).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT RLF
    CLOSE RLF
    STOP RUN.
