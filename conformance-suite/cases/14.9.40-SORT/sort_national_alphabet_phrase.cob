      *>--- conformance-case
      *> id: sort_national_alphabet_phrase
      *> rules: [SR-14.9.40.3-2, 2002-SR-14.8.36.2-3,
      *>    2014-SR-14.9.36.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.2 SR3: "Alphabet-name-2 shall reference an
      *> alphabet that defines a national collating sequence." The
      *> legal side: NAT-A is defined FOR NATIONAL and is the operand
      *> of the phrase COLLATING SEQUENCE FOR NATIONAL.
      *>
      *> The executed SORT names NAT-A and has a numeric key, so it
      *> returns 1, 2, 3 whatever the sequences are. The second SORT
      *> has a national key, which NAT-A orders; it is translated and
      *> not executed (no statement transfers control to it).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT-A FOR NATIONAL IS N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "c14e07.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-REC.
           05  S-NUM PIC 9.
           05  S-NAT PIC N.
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       01  NUM-X PIC X.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY S-NUM
               COLLATING SEQUENCE FOR NATIONAL IS NAT-A
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       NOT-EXECUTED SECTION.
       NOT-P.
           SORT SF ON ASCENDING KEY S-NAT
               COLLATING SEQUENCE FOR NATIONAL IS NAT-A
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE N"A" TO S-NAT.
           MOVE 2 TO S-NUM.
           RELEASE S-REC.
           MOVE 1 TO S-NUM.
           RELEASE S-REC.
           MOVE 3 TO S-NUM.
           RELEASE S-REC.
       OUT-S SECTION.
       OUT-P.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SF
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END MOVE S-NUM TO NUM-X DISPLAY NUM-X
               END-RETURN
           END-PERFORM.
