      *>--- conformance-case
      *> id: w85_pb7196_cd_output_optional_phrases
      *> rules: [1985-FMT-XIV.2.2.2, 1985-SR-XIV.2.2.3-7,
      *>    1985-SR-XIV.2.2.3-10, 1985-SR-XIV.2.2.3-12,
      *>    1985-GR-XIV.2.2.4-16, 2002-FMT-A.1.2.1, 2002-SR-A.1.2.2-8]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB7196): the phrases of format 2 of
      *> the communication description entry (§1985:XIV.2.2.2, CD
      *> cd-name-1 FOR OUTPUT) written in their shortest forms, in
      *> five CDs of one program.
      *>   OA leaves out every optional word: FOR before OUTPUT, IS
      *>     in the five clauses that print it, SYMBOLIC before
      *>     DESTINATION and TIMES after the integer.
      *>   OB writes the DESTINATION TABLE OCCURS clause alone, with
      *>     TIMES, and leaves out the five bracketed clauses around
      *>     it.
      *>   OD and OE write the INDEXED phrase after the table clause:
      *>     OD with BY and two index-names (the ellipsis of
      *>     {index-name-1} ... repeated), OE without BY and with
      *>     one.
      *>   OC writes every bracketed clause, and a level 01 record
      *>     description follows it ("Record description entries
      *>     subordinate to an output CD entry implicitly redefine
      *>     the record area established by the output CD entry.",
      *>     syntax rule 9).
      *> Syntax rule 10, "Data-name-1, data-name-2, data-name-3,
      *> data-name-4, and data-name-5 must be unique within a CD
      *> entry.", gives each clause its own data-name, and with the
      *> DESTINATION TABLE OCCURS clause "data-name-4 and data-name-5
      *> may be referenced only by subscripting" (syntax rule 12),
      *> so OA-ERR, OA-DEST, OC-ERR and OC-DEST carry a subscript.
      *> Expected: each OA item is read back as it was stored. OC-REC
      *> is the record of OC, which has OCCURS 2, and general rule 16
      *> gives 10 plus 13 times 2 characters, 36: DESTINATION COUNT
      *> is positions 1 through 4, TEXT LENGTH 5 through 8, STATUS
      *> KEY 9 and 10, and each occurrence of the table the 13
      *> characters after them, the error key first and the symbolic
      *> destination after it. So the 36 characters moved to OC-REC,
      *> 0002 0007 OK E DEST-ONE-001 F DEST-TWO-002 (the blanks
      *> between the groups are not stored), show as count 2, length
      *> 7, status OK, and occurrence 1 E with DEST-ONE-001, and
      *> occurrence 2 F with DEST-TWO-002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7196A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM-E PIC ZZZ9.
       01  DEST-W PIC X(12).
       COMMUNICATION SECTION.
       CD  OA OUTPUT
           DESTINATION COUNT OA-CNT
           TEXT LENGTH OA-LEN
           STATUS KEY OA-STAT
           DESTINATION TABLE OCCURS 2
           ERROR KEY OA-ERR
           DESTINATION OA-DEST.
       CD  OB FOR OUTPUT
           DESTINATION TABLE OCCURS 3 TIMES.
       CD  OD FOR OUTPUT
           DESTINATION TABLE OCCURS 2 TIMES
               INDEXED BY OD-I1 OD-I2.
       CD  OE FOR OUTPUT
           DESTINATION TABLE OCCURS 2
               INDEXED OE-I1.
       CD  OC FOR OUTPUT
           DESTINATION COUNT IS OC-CNT
           TEXT LENGTH IS OC-LEN
           STATUS KEY IS OC-STAT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OC-ERR
           SYMBOLIC DESTINATION IS OC-DEST.
       01  OC-REC PIC X(36).
       PROCEDURE DIVISION.
       P1.
           MOVE 2 TO OA-CNT.
           MOVE 7 TO OA-LEN.
           MOVE "OK" TO OA-STAT.
           MOVE "E" TO OA-ERR (1).
           MOVE "DEST-ONE-001" TO OA-DEST (1).
           MOVE "F" TO OA-ERR (2).
           MOVE "DEST-TWO-002" TO OA-DEST (2).
           MOVE OA-CNT TO NUM-E.
           DISPLAY "OA COUNT " NUM-E.
           MOVE OA-LEN TO NUM-E.
           DISPLAY "OA LENGTH " NUM-E.
           DISPLAY "OA STATUS " OA-STAT (1:2).
           MOVE OA-DEST (1) TO DEST-W.
           DISPLAY "OA 1 " OA-ERR (1) " " DEST-W.
           MOVE OA-DEST (2) TO DEST-W.
           DISPLAY "OA 2 " OA-ERR (2) " " DEST-W.
           MOVE "00020007OKEDEST-ONE-001FDEST-TWO-002" TO OC-REC.
           MOVE OC-CNT TO NUM-E.
           DISPLAY "OC COUNT " NUM-E.
           MOVE OC-LEN TO NUM-E.
           DISPLAY "OC LENGTH " NUM-E.
           DISPLAY "OC STATUS " OC-STAT (1:2).
           DISPLAY "OC 1 " OC-ERR (1) (1:1) " " OC-DEST (1) (1:12).
           DISPLAY "OC 2 " OC-ERR (2) (1:1) " " OC-DEST (2) (1:12).
           STOP RUN.
