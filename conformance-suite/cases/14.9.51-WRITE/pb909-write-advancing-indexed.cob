*>--- conformance-case
*> id: pb909-write-advancing-indexed
*> rules: [SR-14.9.51.3-3, 2014-FMT-14.9.47.1, 2014-SR-14.9.47.2-3]
*> source-format: free
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.51.3 SR3: "If the organization of the write file is indexed or relative, format 2 shall
*> be specified." Format 2 prints no ADVANCING and no END-OF-PAGE phrase, so a print-control phrase on an
*> indexed WRITE is a syntax-rule violation - the mirror of SR2, which already lands on COBOL1720. It used
*> to be a COBOL1756 deferral ("print-control phrases are for sequential print files") and a run-unit abort.
*> The rule is the same at every edition. COBOL1720 (kb/Work PB909).
*> The WRITE carries no INVALID KEY phrase: beside ADVANCING (Format 1 only) that phrase could not be
*> syntactically associated with the WRITE at all (14.5.3.3; COBOL2269, kb/Work PB3830 review R1-1),
*> and this case witnesses the organization rule, which only the binder knows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB909NWAI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "pb909nwai.dat"
               ORGANIZATION INDEXED ACCESS MODE DYNAMIC
               RECORD KEY IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(8).
       PROCEDURE DIVISION.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           WRITE IX-REC AFTER ADVANCING 1 LINE
           END-WRITE.
           CLOSE IX-FILE.
           STOP RUN.
