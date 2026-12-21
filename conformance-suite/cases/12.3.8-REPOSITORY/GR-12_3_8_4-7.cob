      *>--- conformance-case
      *> id: GR-12_3_8_4-7
      *> rules: [GR-12.3.8.4-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.8.4 GR7 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE.
       END INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE IFACE.
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           IF OBJ = NULL
               DISPLAY "OUTER NULL"
           ELSE
               DISPLAY "OUTER NOT NULL"
           END-IF
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE IFACE.
       PROCEDURE DIVISION.
           SET R TO NULL
           IF R = NULL
               DISPLAY "INNER NULL"
           ELSE
               DISPLAY "INNER NOT NULL"
           END-IF
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM MAINPROG.
