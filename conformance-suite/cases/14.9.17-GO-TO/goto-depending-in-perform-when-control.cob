      *>--- conformance-case
      *> id: goto-depending-in-perform-when-control
      *> rules: [SR-14.9.17.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of goto-depending-in-perform-when: the GO TO
      *> stands after the PERFORM statement. N is 1: control goes to
      *> D1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTDEPW-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-I-O
               CONTINUE
           END-PERFORM
           GO TO D1 D2 DEPENDING ON N.
       D1.
           DISPLAY "D1".
       D2.
           DISPLAY "D2"
           STOP RUN.
