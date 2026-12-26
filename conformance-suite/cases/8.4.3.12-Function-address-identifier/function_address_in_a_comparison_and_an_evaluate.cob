      *>--- conformance-case
      *> id: function_address_in_a_comparison_and_an_evaluate
      *> rules: [GR-8.4.3.12.4-1, 2014-GR-8.4.2.12.3-1,
      *>    GR-8.4.3.12.4-2, 2014-GR-8.4.2.12.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.12.4 GR1 (§2014:8.4.2.12.3 GR1): a
      *> function-address-identifier "creates a unique data item of
      *> class pointer and category function-pointer that contains the
      *> address of a function". Its syntax rules bar it as a receiving
      *> operand alone, so it stands where a function-pointer is
      *> compared, selected on in EVALUATE, or sent by INITIALIZE
      *> REPLACING. FADDRA returns 7 and FADDRB 9. SAME BY CONTENT: the
      *> content of WN names FADDRA. The last line is the result of the
      *> function FP addresses after INITIALIZE. Fails if the
      *> identifier is taken in SET alone, or if two addresses are
      *> compared by anything but the function they name.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "0007" TO R
           GOBACK.
       END FUNCTION FADDRA.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "0009" TO R
           GOBACK.
       END FUNCTION FADDRB.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADDRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADDRA
           FUNCTION FADDRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO FADDRA.
       01  WN PIC X(8) VALUE "FADDRA".
       01  N PIC X(4).
       PROCEDURE DIVISION.
           SET FP TO ADDRESS OF FUNCTION FADDRA
           IF FP = ADDRESS OF FUNCTION FADDRA
               DISPLAY "SAME"
           END-IF
           IF ADDRESS OF FUNCTION FADDRB NOT = FP
               DISPLAY "ANOTHER"
           END-IF
           IF FP = ADDRESS OF FUNCTION WN
               DISPLAY "SAME BY CONTENT"
           END-IF
           IF ADDRESS OF FUNCTION FADDRA = ADDRESS OF FUNCTION FADDRB
               DISPLAY "WRONG"
           ELSE
               DISPLAY "TWO FUNCTIONS"
           END-IF
           IF ADDRESS OF FUNCTION FADDRA = NULL
               DISPLAY "WRONG"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           EVALUATE FP
               WHEN ADDRESS OF FUNCTION FADDRB
                   DISPLAY "WRONG"
               WHEN ADDRESS OF FUNCTION FADDRA
                   DISPLAY "WHEN A"
           END-EVALUATE
           EVALUATE ADDRESS OF FUNCTION FADDRB
               WHEN FP
                   DISPLAY "WRONG"
               WHEN NOT FP
                   DISPLAY "SUBJECT B"
           END-EVALUATE
           INITIALIZE FP REPLACING FUNCTION-POINTER DATA BY
               ADDRESS OF FUNCTION FADDRB
           MOVE FUNCTION FP () TO N
           DISPLAY N
           STOP RUN.
       END PROGRAM FADDRM.
