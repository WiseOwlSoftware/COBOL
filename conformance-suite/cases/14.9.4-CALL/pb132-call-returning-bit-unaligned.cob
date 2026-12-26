*>--- conformance-case
*> id: pb132-call-returning-bit-unaligned
*> rules: [2002-SR-14.8.4.2-8, 2014-SR-14.9.4.2-8, SR-14.9.4.3-8]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb132-call-returning-bit-unaligned-control
*> source-format: free
*>---
*> §2023:14.9.4.3 SR8: identifier-3 "shall be described such that it is aligned on a byte boundary"; the same in
*> §2002:14.8.4.2 SR8 and §2014:14.9.4.2 SR8. B follows a bit item of three bits at the same level, so it starts at
*> the fourth bit of a byte (§2023:8.5.1.6.3).
*> Fails if the alignment is taken only from the leftmost position of a reference modification.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB132N12.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   02 A PIC 1(3) USAGE BIT.
   02 B PIC 1(5) USAGE BIT.
PROCEDURE DIVISION.
MAIN-P.
    CALL "PB132N12S" RETURNING B *> <<
    DISPLAY "DONE"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB132N12S.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1(5) USAGE BIT.
PROCEDURE DIVISION RETURNING L.
SUB-P.
    MOVE B"10110" TO L
    GOBACK.
END PROGRAM PB132N12S.
END PROGRAM PB132N12.
