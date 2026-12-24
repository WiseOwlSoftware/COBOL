      *>--- conformance-case
      *> id: pb9175_two_sign_encodings
      *> rules: [GR-13.18.52.4-4, DOC-A.1-177]
      *> accept: {from: 2002}
      *> files: [pb9175s.cbl, pb9175n.cbl]
      *> build: ["pb9175s.cbl > PB9175S", "pb9175n.cbl > PB9175N", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:13.18.52.4 GR4 leaves the characters of a sign that is not
      *> SEPARATE to the implementor, and WiseOwl's --sign-encoding
      *> chooses them (docs/conformance, DOC-A.1-177). PB9175S is
      *> compiled with ascii and this program with the default, ibm
      *> (wiseowl/options). Each holds such an item, so PB9175S cannot
      *> be made available in this run unit: the exception phrase is
      *> executed, and W keeps its value. PB9175N, compiled with ascii
      *> too, holds signs that are SEPARATE or binary only, which the
      *> option does not change, and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9175M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC S9(3) VALUE -12.
       01 P PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER VALUE -12.
       01 B PIC S9(4) USAGE BINARY VALUE -12.
       PROCEDURE DIVISION.
       P1.
           CALL "PB9175S" USING W
               ON EXCEPTION DISPLAY "NOT AVAILABLE"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL
           IF W = -12 DISPLAY "UNCHANGED" END-IF
           CALL "PB9175N" USING P B
               ON EXCEPTION DISPLAY "NOT AVAILABLE"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL
           IF P = -34 AND B = -56 DISPLAY "RETURNED" END-IF
           STOP RUN.
