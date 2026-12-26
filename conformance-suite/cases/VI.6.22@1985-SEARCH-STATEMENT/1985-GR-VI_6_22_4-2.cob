      *>--- conformance-case
      *> id: 1985-GR-VI_6_22_4-2
      *> rules: [1985-GR-VI.6.22.4-2, 1985-GR-VI.6.22.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.22.4 GR2 (THE SEARCH STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR2 b: the conditions are evaluated when the index "contains a
      *> value that corresponds to an occurrence number that is not
      *> greater than the highest permissible occurrence number". The
      *> third search starts at occurrence 5, the last one: E is found
      *> and IX stays at 5. A compiler that ends a search that starts
      *> at the last occurrence shows NOT FOUND E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCH1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-INIT PIC X(5) VALUE "ABCDE".
       01  TBL REDEFINES TBL-INIT.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3.
           SEARCH ELT AT END DISPLAY "NOT FOUND B"
               WHEN ELT (IX) = "B" DISPLAY "FOUND B".
           SET IX TO 3.
           SEARCH ELT AT END DISPLAY "NOT FOUND D"
               WHEN ELT (IX) = "D" SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND D AT " N-E.
           SET IX TO 5.
           SEARCH ELT AT END DISPLAY "NOT FOUND E"
               WHEN ELT (IX) = "E" SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND E AT " N-E.
           STOP RUN.
