      *>--- conformance-case
      *> id: unequal_sign_between_booleans_and_between_pointers
      *> rules: [FMT-8.8.4.2.2, 2014-FMT-8.8.4.1.1.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.1.1 and §2023:8.8.4.2.2 print IS <> among the
      *> operators of format 2 (boolean) and of format 3 as well as of
      *> format 1.
      *> A is 1100 and B is 1010, so A <> B is true, and A IS <>
      *> B"1100" is false. P and Q hold the addresses of two items, so
      *> P <> Q is true; after SET Q TO P it is false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1NEQBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 1(4) VALUE B"1100".
       01  B PIC 1(4) VALUE B"1010".
       01  P USAGE POINTER.
       01  Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           IF A <> B DISPLAY "1 TRUE" ELSE DISPLAY "1 FALSE" END-IF
           IF A IS <> B"1100" DISPLAY "2 TRUE"
           ELSE DISPLAY "2 FALSE" END-IF
           SET P TO ADDRESS OF A
           SET Q TO ADDRESS OF B
           IF P <> Q DISPLAY "3 TRUE" ELSE DISPLAY "3 FALSE" END-IF
           SET Q TO P
           IF P IS <> Q DISPLAY "4 TRUE" ELSE DISPLAY "4 FALSE" END-IF
           STOP RUN.
