      *>--- conformance-case
      *> id: e85-sort-merge-range-has-declaratives
      *> rules: [1985-GR-XI.4.4.4-7, 1985-GR-XI.4.4.4-10,
      *>     1985-GR-XI.4.1.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR7 and GR10, §1985:XI.4.1.4 GR8: the range of
      *> an input or output procedure includes "all statements in
      *> declarative procedures that are executed as a result of the
      *> execution of statements in the range". H1, H2 and H3 are
      *> empty: a READ with no AT END phrase in the input procedure of
      *> the SORT runs a USE procedure that executes RELEASE; one in
      *> the output procedure of the SORT and one in that of the MERGE
      *> run USE procedures that execute RETURN. The sort file gets
      *> three records, and each output procedure gets the second
      *> record through its USE procedure. A compiler that knows the
      *> RELEASE or RETURN only in the procedure itself loses a record
      *> or fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85C29.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT H1 ASSIGN TO "E85C29A.DAT".
           SELECT H2 ASSIGN TO "E85C29B.DAT".
           SELECT H3 ASSIGN TO "E85C29C.DAT".
           SELECT F1 ASSIGN TO "E85C29D.DAT".
           SELECT F2 ASSIGN TO "E85C29E.DAT".
           SELECT SF ASSIGN TO "E85C29W.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  H1.
       01  H1-R PIC X(2).
       FD  H2.
       01  H2-R PIC X(2).
       FD  H3.
       01  H3-R PIC X(2).
       FD  F1.
       01  R1 PIC X(2).
       FD  F2.
       01  R2 PIC X(2).
       SD  SF.
       01  S-R.
           05 S-K PIC X.
           05 S-V PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON H1.
       D1-P.
           MOVE "2U" TO S-R.
           RELEASE S-R.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON H2.
       D2-P.
           RETURN SF AT END DISPLAY "EARLY END".
           DISPLAY "SORT USE " S-R.
       D3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON H3.
       D3-P.
           RETURN SF AT END DISPLAY "EARLY END".
           DISPLAY "MERGE USE " S-R.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT H1 H2 H3 F1 F2.
           MOVE "AX" TO R1.
           WRITE R1.
           MOVE "CX" TO R1.
           WRITE R1.
           MOVE "BY" TO R2.
           WRITE R2.
           CLOSE H1 H2 H3 F1 F2.
           OPEN INPUT H1 H2 H3.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
               OUTPUT PROCEDURE IS OUT-M.
           CLOSE H1 H2 H3.
           STOP RUN.
       IN-S SECTION.
       I1.
           MOVE "3P" TO S-R.
           RELEASE S-R.
           READ H1.
           MOVE "1P" TO S-R.
           RELEASE S-R.
       OUT-S SECTION.
       O1.
           RETURN SF AT END DISPLAY "EARLY END".
           DISPLAY "SORT " S-R.
           READ H2.
           RETURN SF AT END DISPLAY "EARLY END".
           DISPLAY "SORT " S-R.
           RETURN SF AT END DISPLAY "SORT END".
       OUT-M SECTION.
       N1.
           RETURN SF AT END DISPLAY "EARLY END".
           DISPLAY "MERGE " S-R.
           READ H3.
           RETURN SF AT END DISPLAY "EARLY END".
           DISPLAY "MERGE " S-R.
           RETURN SF AT END DISPLAY "MERGE END".
