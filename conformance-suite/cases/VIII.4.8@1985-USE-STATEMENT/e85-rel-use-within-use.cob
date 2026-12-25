      *>--- conformance-case
      *> id: e85-rel-use-within-use
      *> rules: [1985-GR-VIII.4.8.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.8.4 GR7: "Within a USE procedure, there must not
      *> be the execution of any statement that would cause the
      *> execution of a USE procedure that had previously been invoked
      *> and had not yet returned control to the invoking routine."
      *> Another USE procedure may be invoked there: that of L1 reads
      *> L2 to its end, that of L2 runs and returns to the statement
      *> after the READ in the first one, which returns to the
      *> statement after its own READ. A compiler that keeps one return
      *> for all USE procedures loses the line USE 1 OUT or RETURNED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A18.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L1 ASSIGN TO "E85A18A.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT L2 ASSIGN TO "E85A18B.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  L1.
       01  R1 PIC X(4).
       FD  L2.
       01  R2 PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L1.
       D1-P.
           DISPLAY "USE 1 IN".
           READ L2.
           DISPLAY "USE 1 READ " R2.
           READ L2.
           DISPLAY "USE 1 OUT".
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L2.
       D2-P.
           DISPLAY "USE 2".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT L1 L2.
           MOVE "ONE1" TO R1.
           WRITE R1.
           MOVE "TWO2" TO R2.
           WRITE R2.
           CLOSE L1 L2.
           OPEN INPUT L1 L2.
           READ L1.
           DISPLAY "READ " R1.
           READ L1.
           DISPLAY "RETURNED".
           CLOSE L1 L2.
           STOP RUN.
