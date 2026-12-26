*>--- conformance-case
*> id: pb132-call-bit-unaligned
*> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6, SR-14.9.4.3-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb132-call-bit-unaligned-control
*> source-format: free
*>---
*> §2023:14.9.4.3 SR6: identifier-2 "shall be described such that it is aligned on a byte boundary"; the same in
*> §2002:14.8.4.2 SR6 and §2014:14.9.4.2 SR6. B follows a bit item of three bits at the same level, so it starts at
*> the fourth bit of a byte (§2023:8.5.1.6.3).
*> Fails if the alignment is taken only from the leftmost position of a reference modification.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB132N6.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   02 A PIC 1(3) USAGE BIT.
   02 B PIC 1(5) USAGE BIT.
PROCEDURE DIVISION.
MAIN-P.
    CALL "PB132N6S" USING B *> <<
    DISPLAY "DONE"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB132N6S.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1(5) USAGE BIT.
PROCEDURE DIVISION USING L.
SUB-P.
    MOVE B"10110" TO L
    GOBACK.
END PROGRAM PB132N6S.
END PROGRAM PB132N6.
