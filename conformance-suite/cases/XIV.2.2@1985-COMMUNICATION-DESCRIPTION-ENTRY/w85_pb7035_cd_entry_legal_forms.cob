      *>--- conformance-case
      *> id: w85_pb7035_cd_entry_legal_forms
      *> rules: [1985-SR-XIV.2.2.3-1, 1985-SR-XIV.2.2.3-2,
      *>    1985-SR-XIV.2.2.3-4, 1985-SR-XIV.2.2.3-6,
      *>    1985-SR-XIV.2.2.3-8, 1985-SR-XIV.2.2.3-9,
      *>    1985-SR-XIV.2.2.3-10, 1985-SR-XIV.2.2.3-11,
      *>    1985-SR-XIV.2.2.3-12, 1985-SR-XIV.2.2.3-15,
      *>    1985-FMT-XIV.2.2.2, 1985-SR-XIV.2.1.1-p1,
      *>    1985-SR-XIV.2.1.2-p2, 1985-GR-VI.5.3.4-3,
      *>    1985-GR-VI.5.7.4-3, 1985-FMT-IV.6.3.2.2.1,
      *>    2002-GR-A.1.1.2-p2]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> A witness (kb/Work PB7035): the legal forms of the
      *> syntax rules of §1985:XIV.2.2.3, one program with six CD
      *> entries, all in the COMMUNICATION SECTION ("A CD entry must
      *> appear only in the Communication Section.").
      *>   CIN, FOR INITIAL INPUT, is the one CD with the INITIAL
      *>     clause ("Within a single program, the INITIAL clause may
      *>     be specified in only one CD entry."), and the Procedure
      *>     Division header has no USING phrase. Its eleven clauses
      *>     name eleven different data-names ("must be unique within
      *>     the CD entry"), so each holds its own value below.
      *>   CIN2, FOR INPUT, takes the second option, the eleven
      *>     data-names in a series, FILLER standing in for six of
      *>     them ("Within this series any data-name may be replaced
      *>     by the reserved word FILLER.") and no level 01 entry
      *>     follows ("Either option may be followed by a level 01
      *>     data description entry.").
      *>   CBARE, FOR INPUT with no optional clause, is followed by
      *>     its level 01 entry ("If neither option for specifying
      *>     the interface area is used, a level 01 data description
      *>     entry must follow the CD entry.").
      *>   COUT1, FOR OUTPUT with no DESTINATION TABLE OCCURS clause,
      *>     has one error key and one symbolic destination area,
      *>     referenced without a subscript ("In this case,
      *>     subscripting is not permitted when referencing these
      *>     data items."). Its record is redefined by a second
      *>     level 01 entry that has no VALUE clause ("Multiple
      *>     redefinitions of this record are permitted; however,
      *>     only the first redefinition may contain VALUE clauses."),
      *>     so the second shows the first's VALUE, 0001. A third record
      *>     has an entry with no name, one with a data-name and one
      *>     with FILLER ("a level-number followed by the data-name or
      *>     FILLER clause, if specified", §1985:XIV.2.1.2): its
      *>     O1-STAT-C is positions 9 and 10, where O1-STAT is.
      *>   COUT2, FOR OUTPUT with DESTINATION TABLE OCCURS 2 TIMES,
      *>     references its error key and symbolic destination only
      *>     with a subscript ("data-name-4 and data-name-5 may be
      *>     referenced only by subscripting").
      *>   CIO, FOR I-O, is the third format of §1985:XIV.2.2.2, with
      *>     its terminal and status data-names.
      *> The program runs no message statement. It also shows the
      *> shape of §1985:XIV.2.1.1 p1, "The Communication Section
      *> header is followed by a communication description entry
      *> consisting of a level indicator (CD), a cd-name, and a series
      *> of independent clauses": each CD above is a level indicator,
      *> a cd-name and its clauses. The record descriptions that
      *> follow (O1-REC-A with its subordinate items, CBARE-REC,
      *> O1-REC-B, O1-REC-C) are the §1985:XIV.2.1.2 p2 "set of data
      *> description entries which describe the characteristics of a
      *> particular record", each item moved to and displayed.
      *> Expected: each MOVE is read back from its own data item (the
      *> queue and source areas, wider than the text, by their first
      *> positions).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LEN-E PIC ZZZ9.
       01  CNT-E PIC ZZZ9.
       COMMUNICATION SECTION.
       CD  CIN FOR INITIAL INPUT
           SYMBOLIC QUEUE IS IN-Q
           SYMBOLIC SUB-QUEUE-1 IS IN-S1
           SYMBOLIC SUB-QUEUE-2 IS IN-S2
           SYMBOLIC SUB-QUEUE-3 IS IN-S3
           MESSAGE DATE IS IN-DATE
           MESSAGE TIME IS IN-TIME
           SYMBOLIC SOURCE IS IN-SRC
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       CD  CIN2 FOR INPUT
           I2-Q FILLER FILLER FILLER FILLER FILLER I2-SRC FILLER
           FILLER I2-STAT FILLER.
       CD  CBARE FOR INPUT.
       01  CBARE-REC PIC X(87).
       CD  COUT1 FOR OUTPUT.
       01  O1-REC-A.
           05 O1-COUNT PIC 9(4) VALUE 1.
           05 O1-LEN   PIC 9(4).
           05 O1-STAT  PIC XX.
           05 O1-ERR   PIC X.
           05 O1-DEST  PIC X(12).
       01  O1-REC-B.
           05 O1-ALL   PIC X(23).
       01  O1-REC-C.
           05 PIC X(8).
           05 O1-STAT-C PIC XX.
           05 FILLER   PIC X(13).
       CD  CIO FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       CD  COUT2 FOR OUTPUT
           DESTINATION COUNT IS O2-COUNT
           TEXT LENGTH IS O2-LEN
           STATUS KEY IS O2-STAT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS O2-ERR
           SYMBOLIC DESTINATION IS O2-DEST.
       PROCEDURE DIVISION.
       P1.
           MOVE "QQ" TO IN-Q.
           MOVE "SRC1" TO IN-SRC.
           MOVE "ST" TO IN-STAT.
           MOVE 7 TO IN-LEN.
           MOVE IN-LEN TO LEN-E.
           DISPLAY "CIN " IN-Q (1:2) " " IN-SRC (1:4) " " IN-STAT
               " " LEN-E.
           MOVE "RQ" TO I2-Q.
           MOVE "SRC2" TO I2-SRC.
           MOVE "SU" TO I2-STAT.
           DISPLAY "CIN2 " I2-Q (1:2) " " I2-SRC (1:4) " "
               I2-STAT.
           MOVE SPACES TO CBARE-REC.
           DISPLAY "CBARE [" CBARE-REC (1:3) "]".
           MOVE "TERM1" TO O1-DEST.
           MOVE "E" TO O1-ERR.
           DISPLAY "COUT1 " O1-DEST (1:5) " " O1-ERR " " O1-ALL (1:4).
           MOVE "SX" TO O1-STAT.
           DISPLAY "COUT1 C " O1-STAT-C.
           MOVE "TERM2" TO O2-DEST (2).
           MOVE "F" TO O2-ERR (1).
           MOVE 2 TO O2-COUNT.
           MOVE O2-COUNT TO CNT-E.
           DISPLAY "COUT2 " O2-DEST (2) (1:5) " " O2-ERR (1) " "
               CNT-E.
           MOVE "TM" TO IO-TERM.
           MOVE "XX" TO IO-STAT.
           DISPLAY "CIO " IO-TERM (1:2) " " IO-STAT.
           STOP RUN.
