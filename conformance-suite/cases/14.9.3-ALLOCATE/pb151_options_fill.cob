*>--- conformance-case
*> id: pb151_options_fill
*> rules: [GR-14.9.3.4-6, GR-14.9.3.4-8, GR-14.9.3.4-9, FMT-14.9.3.2]
*> accept: {from: 2023}
*> source-format: free
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB151OF.
       OPTIONS.
           INITIALIZE ALL TO X"51".
      *> 11.9.10.3 SR1: "literal-1 shall specify a one-byte
      *> hexadecimal-alphanumeric literal". The program compares the
      *> storage with the same literal, since the character it stands
      *> for is the coded character set's.
      *> kb/Work PB151 - ISO 14.9.3.4 GR8: with no INITIALIZED phrase the
      *> allocated content "depends on the INITIALIZE clause of the
      *> OPTIONS paragraph. If it is specified, the content is that of
      *> the specified-fill-character" - the clause previously had ZERO
      *> consumers and every allocation space-filled. The INITIALIZED
      *> phrase still wins with binary zeros (GR6), pinned by the
      *> low-value comparison leg.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 B3 PIC X(3) BASED.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE 3 CHARACTERS RETURNING P
           SET ADDRESS OF B3 TO P
           IF B3 = ALL X"51" DISPLAY "B3 FILLED"
           ELSE DISPLAY "B3 NOT FILLED" END-IF
           ALLOCATE 3 CHARACTERS INITIALIZED RETURNING P
           SET ADDRESS OF B3 TO P
           IF B3 = LOW-VALUES DISPLAY "INIT=ZEROS" END-IF
           STOP RUN.
