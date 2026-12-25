      *>--- conformance-case
      *> id: strong_and_intrinsic_in_and_outside_their_contexts
      *> rules: [2002-GR-8.10-p1, 2014-GR-8.10-p1, 2002-SR-8.10-T1.50,
      *>    2002-SR-8.10-T1.24, 2014-SR-8.10-T1.68, 2014-SR-8.10-T1.33,
      *>    SR-8.10-T3.21, SR-8.10-T2.14, GR-8.10-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.10 (§2002:8.10, §2014:8.10): "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
      *> INTRINSIC is a keyword in the function-specifier of the
      *> REPOSITORY paragraph, so MAX is a function without the word
      *> FUNCTION. STRONG is a keyword in the TYPEDEF clause. In the
      *> same program they are the names of data items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8STRW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T IS TYPEDEF STRONG.
           02  T-1 PIC X(3).
       01  STRONG TYPE T.
       01  INTRINSIC PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO T-1 OF STRONG
           DISPLAY T-1 OF STRONG
           COMPUTE INTRINSIC = MAX (3 7 5)
           IF INTRINSIC = 7 DISPLAY "7" END-IF
           STOP RUN.
