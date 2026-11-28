*>--- conformance-case
*> id: pb6260-f3-when-other-unenabled-io-below-2023
*> rules: [GR-14.9.28.4-14, GR-14.9.28.4-17]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6260 - the edition gate of conformance:cases/14.9.28-PERFORM/pb6260_f3_when_other_skips_unenabled_io.
      *> The exception-checking (Format-3) PERFORM with a WHEN OTHER phrase is a COBOL-2023 introduction (Annex E.3.3
      *> item 36), so it is refused at 1985, 2002 and 2014; its positive twin runs at 2023 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6260UNGT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EC-USER-DEMO
               CONTINUE
           WHEN OTHER
               ADD 9 TO N
           END-PERFORM.
           STOP RUN.
