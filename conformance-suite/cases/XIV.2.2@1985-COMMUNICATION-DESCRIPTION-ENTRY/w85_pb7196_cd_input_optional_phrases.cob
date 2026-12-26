      *>--- conformance-case
      *> id: w85_pb7196_cd_input_optional_phrases
      *> rules: [1985-FMT-XIV.2.2.2, 1985-SR-XIV.2.2.3-2,
      *>    1985-SR-XIV.2.2.3-3, 1985-SR-XIV.2.2.3-5,
      *>    1985-SR-XIV.2.2.3-6, 1985-GR-XIV.2.2.4-2, 2002-FMT-A.1.2.1,
      *>    1985-SR-XIV.2.2.3-4, 2002-SR-A.1.2.2-3, 2002-GR-A.1.2.3-2]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB7196): the phrases of format 1 of
      *> the communication description entry (§1985:XIV.2.2.2, CD
      *> cd-name-1 FOR [INITIAL] INPUT) written without their
      *> optional words and in an order other than the printed one,
      *> in three CDs of one program.
      *>   IA is FOR INPUT with all eleven clauses and no optional
      *>     word: SYMBOLIC before
      *>     QUEUE, SUB-QUEUE-1, SUB-QUEUE-2, SUB-QUEUE-3 and
      *>     SOURCE, IS in every clause, and MESSAGE before COUNT
      *>     are all left out. A level 01 record follows it.
      *>   IB is FOR INPUT with three clauses written in the order
      *>     STATUS KEY, MESSAGE COUNT, SYMBOLIC QUEUE ("Except for
      *>     the INITIAL clause, the optional clauses may be written
      *>     in any order."), with SYMBOLIC and IS.
      *>   IC leaves out FOR and takes the second option, the series
      *>     of data-names, naming the eleven; a level 01 record
      *>     follows it.
      *>   ID and IE take the second option too, with no record
      *>     description: ID is FOR INITIAL INPUT, the one CD with the
      *>     INITIAL clause ("Within a single program, the INITIAL
      *>     clause may be specified in only one CD entry."), and IE
      *>     leaves FOR and INITIAL out.
      *> Expected, from general rule 2 (the 87 character record,
      *> followed by IA-REC, "Record description entries following an
      *> input CD entry implicitly redefine the record area",
      *> syntax rule 5): positions 1 through 12 are the queue, 13
      *> through 24, 25 through 36 and 37 through 48 the three
      *> sub-queues, 49 through 54 the date, 55 through 62 the time,
      *> 63 through 74 the source, 75 through 78 the text length,
      *> position 79 the end key, 80 and 81 the status key and 82
      *> through 87 the message count. The program moves one value
      *> to each of those positions of IA-REC and each clause's
      *> data-name shows its own: IA-Q Q-ONE-000001, the
      *> sub-queues S1-ONE-00001, S2-TWO-00002 and S3-THR-00003,
      *> the date 991231, the time 23595999, the source
      *> TERM-0000001, the text length 42, the end key 2, the
      *> status key 00 and the count 9. The positions do not depend
      *> on the order the clauses are written in, so IB-REC, moved
      *> its queue QUEUE-OF-IB1 in positions 1 through 12, ST in 80
      *> and 81 and 000017 in 82 through 87, shows IB-Q, IB-STAT and
      *> IB-CNT as those, 17 for the count; and the series of IC,
      *> whose data-names "taken in order, correspond to the
      *> data-names defined by these clauses" (general rule 2), is
      *> the same record: IC-REC moved QUEUE-OF-IC1 in positions 1
      *> through 12, SRC-OF-IC-01 in 63 through 74 and 000023 in 82
      *> through 87 shows IC-Q, IC-SRC and IC-CNT (23). The
      *> data-names are unique within their CDs (syntax rule 6).
      *> ID and IE show the implicit descriptions of the series
      *> items by what a MOVE keeps of a value too long for them:
      *> the queue name ID-Q has 12 characters, so the 22 characters
      *> ID-QUEUE-NAME-TOO-LONG leave ID-QUEUE-NAM; ID-LEN, "an
      *> integer of 4 digits", keeps 2345 of 12345 and ID-CNT, "an
      *> integer of 6 digits", 234567 of 1234567; ID-END has 1
      *> character; IE-SRC has 12 characters, SOURCE-OF-IE, IE-DATE
      *> has 6 digits and IE-TIME 8, so 123456789 leaves 23456789.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7196B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NAME-W PIC X(12).
       01  DATE-E PIC Z(5)9.
       01  TIME-E PIC Z(7)9.
       01  LEN-E PIC ZZZ9.
       01  CNT-E PIC Z(5)9.
       COMMUNICATION SECTION.
       CD  IA FOR INPUT
           QUEUE IA-Q
           SUB-QUEUE-1 IA-S1
           SUB-QUEUE-2 IA-S2
           SUB-QUEUE-3 IA-S3
           MESSAGE DATE IA-DATE
           MESSAGE TIME IA-TIME
           SOURCE IA-SRC
           TEXT LENGTH IA-LEN
           END KEY IA-END
           STATUS KEY IA-STAT
           COUNT IA-CNT.
       01  IA-REC PIC X(87).
       CD  IB FOR INPUT
           STATUS KEY IS IB-STAT
           MESSAGE COUNT IS IB-CNT
           SYMBOLIC QUEUE IS IB-Q.
       01  IB-REC PIC X(87).
       CD  IC INPUT
           IC-Q IC-S1 IC-S2 IC-S3 IC-DATE IC-TIME IC-SRC IC-LEN
           IC-END IC-STAT IC-CNT.
       01  IC-REC PIC X(87).
       CD  ID FOR INITIAL INPUT
           ID-Q ID-S1 ID-S2 ID-S3 ID-DATE ID-TIME ID-SRC ID-LEN
           ID-END ID-STAT ID-CNT.
       CD  IE INPUT
           IE-Q IE-S1 IE-S2 IE-S3 IE-DATE IE-TIME IE-SRC IE-LEN
           IE-END IE-STAT IE-CNT.
       PROCEDURE DIVISION.
       P1.
           MOVE "Q-ONE-000001" TO IA-REC (1:12).
           MOVE "S1-ONE-00001" TO IA-REC (13:12).
           MOVE "S2-TWO-00002" TO IA-REC (25:12).
           MOVE "S3-THR-00003" TO IA-REC (37:12).
           MOVE "991231" TO IA-REC (49:6).
           MOVE "23595999" TO IA-REC (55:8).
           MOVE "TERM-0000001" TO IA-REC (63:12).
           MOVE "0042" TO IA-REC (75:4).
           MOVE "2" TO IA-REC (79:1).
           MOVE "00" TO IA-REC (80:2).
           MOVE "000009" TO IA-REC (82:6).
           MOVE IA-Q TO NAME-W.
           DISPLAY "IA QUEUE " NAME-W.
           MOVE IA-S1 TO NAME-W.
           DISPLAY "IA SUB1 " NAME-W.
           MOVE IA-S2 TO NAME-W.
           DISPLAY "IA SUB2 " NAME-W.
           MOVE IA-S3 TO NAME-W.
           DISPLAY "IA SUB3 " NAME-W.
           MOVE IA-DATE TO DATE-E.
           DISPLAY "IA DATE " DATE-E.
           MOVE IA-TIME TO TIME-E.
           DISPLAY "IA TIME " TIME-E.
           MOVE IA-SRC TO NAME-W.
           DISPLAY "IA SOURCE " NAME-W.
           MOVE IA-LEN TO LEN-E.
           DISPLAY "IA LENGTH " LEN-E.
           DISPLAY "IA END " IA-END (1:1).
           DISPLAY "IA STATUS " IA-STAT (1:2).
           MOVE IA-CNT TO CNT-E.
           DISPLAY "IA COUNT " CNT-E.
           MOVE "QUEUE-OF-IB1" TO IB-REC (1:12).
           MOVE "ST" TO IB-REC (80:2).
           MOVE "000017" TO IB-REC (82:6).
           MOVE IB-CNT TO CNT-E.
           DISPLAY "IB " IB-Q (1:12) " " IB-STAT (1:2) " " CNT-E.
           MOVE "QUEUE-OF-IC1" TO IC-REC (1:12).
           MOVE "SRC-OF-IC-01" TO IC-REC (63:12).
           MOVE "000023" TO IC-REC (82:6).
           MOVE IC-CNT TO CNT-E.
           DISPLAY "IC " IC-Q (1:12) " " IC-SRC (1:12) " " CNT-E.
           MOVE "ID-QUEUE-NAME-TOO-LONG" TO ID-Q.
           MOVE ID-Q TO NAME-W.
           DISPLAY "ID QUEUE " NAME-W.
           MOVE 12345 TO ID-LEN.
           MOVE ID-LEN TO LEN-E.
           DISPLAY "ID LENGTH " LEN-E.
           MOVE 1234567 TO ID-CNT.
           MOVE ID-CNT TO CNT-E.
           DISPLAY "ID COUNT " CNT-E.
           MOVE "9" TO ID-END.
           DISPLAY "ID END " ID-END (1:1).
           MOVE "SOURCE-OF-IE" TO IE-SRC.
           MOVE IE-SRC TO NAME-W.
           DISPLAY "IE SOURCE " NAME-W.
           MOVE 987654 TO IE-DATE.
           MOVE IE-DATE TO DATE-E.
           DISPLAY "IE DATE " DATE-E.
           MOVE 123456789 TO IE-TIME.
           MOVE IE-TIME TO TIME-E.
           DISPLAY "IE TIME " TIME-E.
           STOP RUN.
