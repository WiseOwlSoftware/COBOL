*>--- conformance-case
*> id: ref_mod_zero_length
*> rules: [GR-7.3.23.3-1, GR-8.4.3.3.4-5, GR-7.1-T2.16, GR-7.3.23.1-p1]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
      *> REF-MOD-ZERO-LENGTH directive (ISO/IEC 1989:2023 §2023:7.3.23; §2023:8.4.3.3.4 GR5c;
      *> Annex E.3.3 item 23). When the directive is ON a reference-modification result
      *> MAY be zero-length: WS-X(3:0) is allowed WITHOUT raising EC-BOUND-REF-MOD, even
      *> under >>TURN EC-BOUND-REF-MOD CHECKING ON (the zero-length source MOVEd to the
      *> 5-char receiver space-fills it; EXCEPTION-STATUS stays clear). The directive
      *> relaxes ONLY the zero-length aspect (§2023:8.4.3.3.4 GR5c "the result may also be
      *> zero") — an out-of-range leftmost WS-X(7:2) (7 > the 5-position size) STILL
      *> raises the fatal EC-BOUND-REF-MOD, which the USE AFTER EXCEPTION declarative
      *> reports and RESUME AT NEXT STATEMENT continues past (WS-Z unchanged).
      >>REF-MOD-ZERO-LENGTH ON
      >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD-ZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "HELLO".
       01 WS-Y PIC X(5) VALUE "-----".
       01 WS-Z PIC X(2) VALUE "??".
       01 WS-P PIC 9 VALUE 0.
       01 WS-L PIC S9 VALUE -1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE WS-X (3:0) TO WS-Y.
           DISPLAY "Y=[" WS-Y "]".
           DISPLAY "S1=" FUNCTION EXCEPTION-STATUS.
      *> the RECEIVING half (review V31): a figurative store into a zero-length
      *> slice is a NO-OP (14.9.25.4 GR1 - the receiver is left unchanged),
      *> never a raise while the directive is ON (8.4.3.3.4 GR5c). Before the
      *> V31 fix the WriteFill arm dropped AllowZeroLength and raised here.
           MOVE SPACES TO WS-X (3:0).
           DISPLAY "X=[" WS-X "]".
           DISPLAY "S2=" FUNCTION EXCEPTION-STATUS.
           MOVE WS-X (7:2) TO WS-Z.
           DISPLAY "Z=[" WS-Z "]".
      *> A leftmost position of zero is no zero length: it raises too. Fails if the
      *> directive lets zero pass for both operands.
           MOVE WS-X (WS-P:2) TO WS-Z.
           DISPLAY "P=[" WS-Z "]".
      *> A negative length is no zero length: "the result may also be zero", no more.
      *> Fails if the directive drops the check of the length.
           MOVE WS-X (2:WS-L) TO WS-Z.
           DISPLAY "L=[" WS-Z "]".
      *> The leftmost position 6 is beyond the 5 positions of WS-X, also with the
      *> length zero, which GR5 c alone relaxes: GR5 b has no exception.
      *> Fails if an empty slice behind the last position is allowed.
           MOVE 6 TO WS-P.
           MOVE WS-X (WS-P:0) TO WS-Z.
           DISPLAY "E=[" WS-Z "]".
           STOP RUN.
