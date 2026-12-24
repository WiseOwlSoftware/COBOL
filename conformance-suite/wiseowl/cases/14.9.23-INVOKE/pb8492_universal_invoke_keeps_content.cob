      *>--- conformance-case
      *> id: pb8492_universal_invoke_keeps_content
      *> rules: [GR-14.9.23.4-8, GR-14.2.3-8, GR-8.8.4.4.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8492. 14.2.3 general rule 8: "the activated runtime
      *> element operates as if the formal parameter occupies the same
      *> storage area as the argument", so the formal has the
      *> argument's bytes, a valid number or not, whichever kind of
      *> object reference invokes the method. 14.9.23.4 general rule 8:
      *> the result of the method is placed into the returning item.
      *> Each invocation is made through a typed reference (T) and a
      *> universal one (U), and both halves are the same.
      *> CHK: the formal is a packed item that holds the digits A to F,
      *> no valid representation of its usage, so it is NOT NUMERIC
      *> (8.8.4.4.4 general rule 3 n) 1 c), and its bytes are the
      *> argument's. CHKP tests the same content through a formal that
      *> nothing redefines, CHKZ one of usage DISPLAY. SETP stores a
      *> byte pattern that is no number into the formal, which the
      *> argument then holds. GETP returns it.
      *> READF reads a valid argument and stores nothing: a sign code
      *> that is not the one a store writes is still there after it.
      *> Each line can fail: an argument that crosses as a number loses
      *> the pattern.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8492M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P8492C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T OBJECT REFERENCE FACTORY OF P8492C.
       01 U OBJECT REFERENCE.
       01 G.
          02 D PIC S9(5) PACKED-DECIMAL.
       01 Z.
          02 N PIC S9(3) DISPLAY.
       PROCEDURE DIVISION.
           SET T TO P8492C.
           SET U TO P8492C.
           DISPLAY "T".
           MOVE X"ABCDEF" TO G.
           INVOKE T "CHK" USING D.
           INVOKE T "CHKP" USING D.
           MOVE X"12345F" TO G.
           INVOKE T "READF" USING D.
           PERFORM SHOW-F.
           INVOKE T "SETP" USING D.
           PERFORM SHOW-A.
           MOVE 0 TO D.
           INVOKE T "GETP" RETURNING D.
           PERFORM SHOW-A.
           MOVE "1 2" TO Z.
           INVOKE T "CHKZ" USING N.
           DISPLAY "[" Z "]".
           DISPLAY "U".
           MOVE X"ABCDEF" TO G.
           INVOKE U "CHK" USING D.
           INVOKE U "CHKP" USING D.
           MOVE X"12345F" TO G.
           INVOKE U "READF" USING D.
           PERFORM SHOW-F.
           INVOKE U "SETP" USING D.
           PERFORM SHOW-A.
           MOVE 0 TO D.
           INVOKE U "GETP" RETURNING D.
           PERFORM SHOW-A.
           MOVE "1 2" TO Z.
           INVOKE U "CHKZ" USING N.
           DISPLAY "[" Z "]".
           STOP RUN.
       SHOW-F.
           IF G = X"12345F" DISPLAY "READF: KEPT"
               ELSE DISPLAY "READF: CHANGED".
       SHOW-A.
           IF G = X"ABCDEF" DISPLAY "PATTERN: ARRIVED"
               ELSE DISPLAY "PATTERN: LOST".
           IF D NUMERIC DISPLAY "NUMERIC"
               ELSE DISPLAY "NOT NUMERIC".
       END PROGRAM P8492M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P8492C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. CHK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC S9(5) PACKED-DECIMAL.
       01 FX REDEFINES F PIC X(3).
       PROCEDURE DIVISION USING F.
           IF FX = X"ABCDEF" DISPLAY "CHK: THE BYTES"
               ELSE DISPLAY "CHK: OTHER BYTES".
           IF F NUMERIC DISPLAY "CHK: NUMERIC"
               ELSE DISPLAY "CHK: NOT NUMERIC".
       END METHOD CHK.
       METHOD-ID. READF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC S9(5) PACKED-DECIMAL.
       PROCEDURE DIVISION USING F.
           IF F = 12345 DISPLAY "READF: 12345"
               ELSE DISPLAY "READF: OTHER".
       END METHOD READF.
       METHOD-ID. SETP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC S9(5) PACKED-DECIMAL.
       01 FX REDEFINES F PIC X(3).
       PROCEDURE DIVISION USING F.
           MOVE X"ABCDEF" TO FX.
       END METHOD SETP.
       METHOD-ID. GETP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC S9(5) PACKED-DECIMAL.
       01 RX REDEFINES R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE X"ABCDEF" TO RX.
       END METHOD GETP.
       METHOD-ID. CHKP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC S9(5) PACKED-DECIMAL.
       PROCEDURE DIVISION USING F.
           IF F NUMERIC DISPLAY "CHKP: NUMERIC"
               ELSE DISPLAY "CHKP: NOT NUMERIC".
       END METHOD CHKP.
       METHOD-ID. CHKZ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC S9(3) DISPLAY.
       PROCEDURE DIVISION USING F.
           IF F NUMERIC DISPLAY "CHKZ: NUMERIC"
               ELSE DISPLAY "CHKZ: NOT NUMERIC".
       END METHOD CHKZ.
       END FACTORY.
       END CLASS P8492C.
