      *>--- conformance-case
      *> id: GR-8_1_2-p17
      *> rules: [GR-8.1.2-p17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.1.2: WiseOwl has one coded character set at compile
      *> time and run time (DOC-A.1-34), so a literal is unchanged; a
      *> hexadecimal literal is not converted in any case. ORD = code
      *> unit + 1 (DOC-A.1-8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITCONV.
       PROCEDURE DIVISION.
           IF FUNCTION ORD("€") = 8365 DISPLAY "EURO=EQ"
              ELSE DISPLAY "EURO=NE" END-IF
           IF FUNCTION ORD(N"€") = 8365 DISPLAY "NEURO=EQ"
              ELSE DISPLAY "NEURO=NE" END-IF
           IF FUNCTION ORD(X"41") = 66 DISPLAY "HEX=EQ"
              ELSE DISPLAY "HEX=NE" END-IF
           IF FUNCTION ORD(NX"20AC") = 8365 DISPLAY "NHEX=EQ"
              ELSE DISPLAY "NHEX=NE" END-IF
           STOP RUN.
