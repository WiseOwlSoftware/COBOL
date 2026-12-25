      *>--- conformance-case
      *> id: goto-in-when-common-control
      *> rules: [SR-14.9.17.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of goto-in-when-common: the GO TO stands after
      *> the PERFORM statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTWCOM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-I-O
               CONTINUE
           WHEN COMMON EXCEPTION
               CONTINUE
           END-PERFORM
           GO TO DONE.
       DONE.
           DISPLAY "END"
           STOP RUN.
