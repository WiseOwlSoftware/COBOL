      *>--- conformance-case
      *> id: call_returning_bit_slice_of_variable_length
      *> rules: [SR-14.9.4.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR8 asks of identifier-3, a bit data item, that
      *> "subscripting and the leftmost position in a reference
      *> modification" consist of literals or of expressions of
      *> literals. It says nothing of the length, so the data item K is
      *> allowed there (2002 and 2014 speak of the whole reference
      *> modification). The called program returns eight bits, which go
      *> to positions 9 to 16 of B; the other bits of B stay zero.
      *> Fails if the rule of 2002 and 2014 is applied, and the program
      *> is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRBVM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 8.
       01 B PIC 1(24) USAGE BIT VALUE B"000000000000000000000000".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CRBVS" RETURNING B (9:K)
           IF B = B"000000001010010100000000"
               DISPLAY "OK"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRBVS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE B"10100101" TO L
           GOBACK.
       END PROGRAM CRBVS.
       END PROGRAM CRBVM.
