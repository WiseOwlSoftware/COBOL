      *>--- conformance-case
      *> id: record_delimiter_of_a_feature_name
      *> rules: [FMT-12.4.5.11.2, SR-12.4.5.11.3-1,
      *>    SR-12.4.5.11.3-2, 2014-SR-12.4.4.10.2-2,
      *>    2002-SR-12.3.4.11.2-2,
      *>    GR-12.4.5.11.4-1, 2014-FMT-12.4.4.10.1,
      *>    2014-SR-12.4.4.10.2-1, 2014-GR-12.4.4.10.3-1,
      *>    2002-FMT-12.3.4.11.1, 2002-SR-12.3.4.11.2-1,
      *>    2002-GR-12.3.4.11.3-1, 2002-FMT-12.3.4.1, 2014-FMT-12.4.4.1,
      *>    FMT-12.4.5.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.11.2 SR1: "The RECORD DELIMITER clause may be
      *> specified only for variable-length records", which the RECORD
      *> IS VARYING clause specifies. The operand is the format's
      *> second one, a feature-name, whose method of finding a
      *> record's length is the implementor's (§2002:12.3.4.11.3 GR4);
      *> "Any method used shall not be reflected in the record area or
      *> the record size used within the function, method, or program"
      *> (GR1). So each record comes back with the characters and the
      *> size it was written with: 3, 8 and 5.
      *> "The implementor shall specify the names available for use as
      *> feature-name-1" (§2002:12.3.4.11.2 SR2): the harness writes one
      *> of them, which the clause has to accept. Not shown: which
      *> other names there are, and that a document lists them.
      *> A program refused, or a record that shows its delimiter,
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFEAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RDFEAT.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS SUITE-RECORD-DELIMITER.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON REC-SIZE.
       01  R PIC X(8).
       WORKING-STORAGE SECTION.
       01  REC-SIZE PIC 99.
       01  SIZE-E   PIC Z9.
       01  WS-EOF   PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "ABC" TO R
           MOVE 3 TO REC-SIZE
           WRITE R
           MOVE "ABCDEFGH" TO R
           MOVE 8 TO REC-SIZE
           WRITE R
           MOVE "VWXYZ" TO R
           MOVE 5 TO REC-SIZE
           WRITE R
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL WS-EOF = "Y"
               READ F
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE REC-SIZE TO SIZE-E
                       DISPLAY SIZE-E " [" R (1:REC-SIZE) "]"
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
