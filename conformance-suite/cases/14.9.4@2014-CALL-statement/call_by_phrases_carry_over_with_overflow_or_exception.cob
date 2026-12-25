      *>--- conformance-case
      *> id: call_by_phrases_carry_over_with_overflow_or_exception
      *> rules: [2002-GR-14.8.4.3-5, 2014-GR-14.9.4.3-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.3 GR5 (§2002:14.8.4.3 GR5), under the heading of
      *> formats 1 and 2: "Both the BY CONTENT and BY REFERENCE phrases
      *> are transitive across the parameters that follow them until
      *> another BY CONTENT or BY REFERENCE phrase is encountered. If
      *> neither the BY CONTENT nor the BY REFERENCE phrase is
      *> specified prior to the first parameter, the BY REFERENCE
      *> phrase is assumed." The same USING phrase stands in a CALL
      *> with ON OVERFLOW (format 1) and in one with ON EXCEPTION
      *> (format 2). A has no phrase, B and C are BY CONTENT, D and E
      *> BY REFERENCE. The called program moves "X" to its five
      *> parameters, so A, D and E show X, and B and C keep their
      *> letters, in each line. Fails if a phrase ends at its first
      *> parameter, in either format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3TRV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W.
          05 A PIC X.
          05 B PIC X.
          05 C PIC X.
          05 D PIC X.
          05 E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDE" TO W
           CALL "P3TRVS" USING A BY CONTENT B C BY REFERENCE D E
               ON OVERFLOW DISPLAY "NOT CALLED"
           END-CALL
           DISPLAY "OVERFLOW  " W
           MOVE "ABCDE" TO W
           CALL "P3TRVS" USING A BY CONTENT B C BY REFERENCE D E
               ON EXCEPTION DISPLAY "NOT CALLED"
           END-CALL
           DISPLAY "EXCEPTION " W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3TRVS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X.
       01 L2 PIC X.
       01 L3 PIC X.
       01 L4 PIC X.
       01 L5 PIC X.
       PROCEDURE DIVISION USING L1 L2 L3 L4 L5.
       P1.
           MOVE "X" TO L1 L2 L3 L4 L5
           GOBACK.
       END PROGRAM P3TRVS.
       END PROGRAM P3TRV.
