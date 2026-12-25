      *>--- conformance-case
      *> id: w85_pb7196_cd_io_optional_phrases
      *> rules: [1985-FMT-XIV.2.2.2, 1985-SR-XIV.2.2.3-2,
      *>    1985-SR-XIV.2.2.3-3, 1985-SR-XIV.2.2.3-14,
      *>    1985-SR-XIV.2.2.3-15, 1985-GR-XIV.2.2.4-24,
      *>    2002-FMT-A.1.2.1, 2002-SR-A.1.2.2-2, 1985-SR-XIV.2.2.3-4,
      *>    2002-SR-A.1.2.2-3]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> Witness (kb/Work PB7196): the phrases of format 3 of the
      *> communication description entry (§1985:XIV.2.2.2, CD
      *> cd-name-1 FOR [INITIAL] I-O) written without their optional
      *> words and in an order other than the printed one, in three
      *> CDs of one program.
      *>   XA is FOR I-O with all six clauses and no optional word:
      *>     IS and SYMBOLIC before TERMINAL are left out. A level
      *>     01 record follows it.
      *>   XB is FOR I-O with two clauses, STATUS KEY IS and
      *>     SYMBOLIC TERMINAL IS, written in that order, the reverse of
      *>     the printed one ("Except for the INITIAL clause, the
      *>     optional clauses may be written in any order."). A
      *>     level 01 record follows it.
      *>   XC takes the second option, the series of data-names,
      *>     naming the six; a level 01 record follows it.
      *>   XD and XE take the second option too, with no record
      *>     description: XD is FOR INITIAL I-O, the one CD with the
      *>     INITIAL clause ("Within a single program, the INITIAL
      *>     clause may be specified in only one CD entry."), and XE
      *>     leaves FOR and INITIAL out.
      *> Expected, from general rule 24 (the 33 character record,
      *> redefined by the level 01 records, syntax rule 14):
      *> positions 1 through 6 are the message date, 7 through 14
      *> the message time, 15 through 26 the symbolic terminal, 27
      *> through 30 the text length, position 31 the end key and 32
      *> and 33 the status key. The program moves a value to those
      *> positions of XA-REC, and each clause's data-name shows its
      *> own: XA-DATE 991231, XA-TIME 23595999, XA-TERM
      *> TERM-0000001, XA-LEN 42, XA-END 2, XA-STAT 00. The
      *> positions do not depend on the order of the clauses, so
      *> XB-REC moved TERM-OF-XB-1 in positions 15 through 26 and ST
      *> in 32 and 33 shows XB-TERM and XB-STAT as those, and the
      *> series of XC, whose data-names "taken in order, correspond
      *> to the data-names defined by these clauses" (general rule
      *> 24), is the same record: XC-REC moved 235959 in 7 through
      *> 12 and 99 in 13 and 14 shows the time XC-TIME 23595999 as
      *> it did for XA. The data-names are unique within their CDs
      *> (syntax rule 15). XD and XE show the implicit descriptions
      *> of the series items by what a MOVE keeps of a value too long
      *> for them: XD-TERM has 12 characters, so TERMINAL-NAME-TOO-LONG
      *> leaves TERMINAL-NAM; XD-LEN, "an integer of 4 digits", keeps
      *> 2345 of 12345; XD-END has 1 character; XE-DATE has 6 digits,
      *> 234567 of 1234567, and XE-TIME 8, 23456789 of 123456789;
      *> XE-STAT has 2 characters, ZZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7196C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NAME-W PIC X(12).
       01  DATE-E PIC Z(5)9.
       01  TIME-E PIC Z(7)9.
       01  LEN-E PIC ZZZ9.
       COMMUNICATION SECTION.
       CD  XA FOR I-O
           MESSAGE DATE XA-DATE
           MESSAGE TIME XA-TIME
           TERMINAL XA-TERM
           TEXT LENGTH XA-LEN
           END KEY XA-END
           STATUS KEY XA-STAT.
       01  XA-REC PIC X(33).
       CD  XB FOR I-O
           STATUS KEY IS XB-STAT
           SYMBOLIC TERMINAL IS XB-TERM.
       01  XB-REC PIC X(33).
       CD  XC I-O
           XC-DATE XC-TIME XC-TERM XC-LEN XC-END XC-STAT.
       01  XC-REC PIC X(33).
       CD  XD FOR INITIAL I-O
           XD-DATE XD-TIME XD-TERM XD-LEN XD-END XD-STAT.
       CD  XE I-O
           XE-DATE XE-TIME XE-TERM XE-LEN XE-END XE-STAT.
       PROCEDURE DIVISION.
       P1.
           MOVE "991231" TO XA-REC (1:6).
           MOVE "23595999" TO XA-REC (7:8).
           MOVE "TERM-0000001" TO XA-REC (15:12).
           MOVE "0042" TO XA-REC (27:4).
           MOVE "2" TO XA-REC (31:1).
           MOVE "00" TO XA-REC (32:2).
           MOVE XA-DATE TO DATE-E.
           DISPLAY "XA DATE " DATE-E.
           MOVE XA-TIME TO TIME-E.
           DISPLAY "XA TIME " TIME-E.
           MOVE XA-TERM TO NAME-W.
           DISPLAY "XA TERMINAL " NAME-W.
           MOVE XA-LEN TO LEN-E.
           DISPLAY "XA LENGTH " LEN-E.
           DISPLAY "XA END " XA-END (1:1).
           DISPLAY "XA STATUS " XA-STAT (1:2).
           MOVE "TERM-OF-XB-1" TO XB-REC (15:12).
           MOVE "ST" TO XB-REC (32:2).
           MOVE XB-TERM TO NAME-W.
           DISPLAY "XB " NAME-W " " XB-STAT (1:2).
           MOVE "235959" TO XC-REC (7:6).
           MOVE "99" TO XC-REC (13:2).
           MOVE XC-TIME TO TIME-E.
           DISPLAY "XC TIME " TIME-E.
           MOVE "TERMINAL-NAME-TOO-LONG" TO XD-TERM.
           MOVE XD-TERM TO NAME-W.
           DISPLAY "XD TERMINAL " NAME-W.
           MOVE 12345 TO XD-LEN.
           MOVE XD-LEN TO LEN-E.
           DISPLAY "XD LENGTH " LEN-E.
           MOVE "7" TO XD-END.
           DISPLAY "XD END " XD-END (1:1).
           MOVE 1234567 TO XE-DATE.
           MOVE XE-DATE TO DATE-E.
           DISPLAY "XE DATE " DATE-E.
           MOVE 123456789 TO XE-TIME.
           MOVE XE-TIME TO TIME-E.
           DISPLAY "XE TIME " TIME-E.
           MOVE "ZZ" TO XE-STAT.
           DISPLAY "XE STATUS " XE-STAT (1:2).
           STOP RUN.
