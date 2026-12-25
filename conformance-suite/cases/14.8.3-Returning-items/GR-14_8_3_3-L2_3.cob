      *>--- conformance-case
      *> id: GR-14_8_3_3-L2_3
      *> rules: [GR-14.8.3.3-L2.3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3: "Comma picture symbols match if and only if
      *> the DECIMAL-POINT IS COMMA clause is in effect for both the
      *> activating and the activated runtime elements or for neither
      *> of them." It is in effect for neither, so the PICTURE clauses
      *> of the two returning items, written alike with a comma, are
      *> the same. The rule applies because the CALL statement has the
      *> NESTED phrase.
      *> Fails if the pair is refused, or if the edited value does not
      *> arrive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT PIC ZZ,ZZ9.99.
       01 WS-V PIC 9(5)V99 VALUE 12345.67.
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING WS-V
               RETURNING WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AMT PIC 9(5)V99.
       01 RES PIC ZZ,ZZ9.99.
       PROCEDURE DIVISION USING AMT RETURNING RES.
           MOVE AMT TO RES
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
