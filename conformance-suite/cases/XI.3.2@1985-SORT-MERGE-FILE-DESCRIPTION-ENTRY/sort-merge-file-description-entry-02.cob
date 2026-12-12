      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XI_3_2_4-1
      *> rules: [1985-GR-XI.3.2.4-1]
      *> accept: [85]
      *>---
      *> §1985:XI.3.2.4 GR1 (THE SORT-MERGE FILE DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDDATA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE
           DATA RECORD IS SORT-REC.
       01  SORT-REC.
           05 SORT-KEY PIC X(5).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M1.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-SEC
               OUTPUT PROCEDURE IS OUT-SEC.
           EXIT PROGRAM.
       IN-SEC SECTION.
       I1.
           MOVE "BBBBB" TO SORT-KEY.
           RELEASE SORT-REC.
           MOVE "AAAAA" TO SORT-KEY.
           RELEASE SORT-REC.
       OUT-SEC SECTION.
       O1.
           RETURN SORT-FILE AT END DISPLAY "EOF".
           DISPLAY SORT-KEY.
           RETURN SORT-FILE AT END DISPLAY "EOF".
           DISPLAY SORT-KEY.
       END PROGRAM SDDATA.
      *>--- test
      *> id: g85_bf07_11
      *> rules: [1985-SR-XI.3.2.3-2, 1985-GR-XI.3.2.4-2]
      *> accept: [85]
      *>---
      *> §1985:XI.3.2.3 SR2 - "The clauses which follow file-name-1 are
      *> optional, and their order of appearance is immaterial."
      *>   SD-A has no clause at all; SD-B writes DATA RECORD before
      *>   RECORD CONTAINS (the format prints RECORD first). Both must
      *>   be accepted and sort (A1, B1).
      *> §1985:XI.3.2.4 GR2 - "The RECORD clause for the Sort-Merge
      *> module is the same as the RECORD clause for the Sequential I-O
      *> module." So the three formats of §1985:VII.3.8 hold in an SD:
      *>   SD-B format 1, RECORD CONTAINS 4 CHARACTERS;
      *>   SD-C format 2, RECORD IS VARYING IN SIZE FROM 2 TO 6
      *>     CHARACTERS DEPENDING ON C-LEN;
      *>   SD-D format 3, RECORD CONTAINS 2 TO 6 CHARACTERS.
      *>   For SD-C, §1985:VII.3.8.4 GR10a: on RELEASE the record's
      *>   length is C-LEN's content; GR11: after a successful RETURN
      *>   C-LEN holds the length of the record just returned. Records
      *>   (key, length) Z/3, A/6, M/2 return A6 M2 Z3 (C1). Only the
      *>   key and C-LEN are shown: the area past a short record is not
      *>   defined. The key lies in the first 2 positions (the minimum
      *>   record size, §1985:XI.4.4.3 SR4f).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0711.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SD-A ASSIGN TO "BF0711AW".
           SELECT SD-B ASSIGN TO "BF0711BW".
           SELECT SD-C ASSIGN TO "BF0711CW".
           SELECT SD-D ASSIGN TO "BF0711DW".
       DATA DIVISION.
       FILE SECTION.
       SD  SD-A.
       01  A-REC.
           05  A-KEY PIC X.
       SD  SD-B
           DATA RECORD IS B-REC
           RECORD CONTAINS 4 CHARACTERS.
       01  B-REC.
           05  B-KEY PIC X.
           05  B-REST PIC X(3).
       SD  SD-C
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
               DEPENDING ON C-LEN.
       01  C-REC.
           05  C-KEY PIC X.
           05  C-REST PIC X(5).
       SD  SD-D
           RECORD CONTAINS 2 TO 6 CHARACTERS.
       01  D-SHORT.
           05  D-KEY PIC X.
           05  FILLER PIC X.
       01  D-LONG PIC X(6).
       WORKING-STORAGE SECTION.
       01  C-LEN PIC 9.
       01  RESULT-LINE PIC X(6) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SD-A ON ASCENDING KEY A-KEY
               INPUT PROCEDURE IS A-IN
               OUTPUT PROCEDURE IS A-OUT.
           DISPLAY "A1=" RESULT-LINE.
           SORT SD-B ON DESCENDING KEY B-KEY
               INPUT PROCEDURE IS B-IN
               OUTPUT PROCEDURE IS B-OUT.
           DISPLAY "B1=" RESULT-LINE.
           SORT SD-C ON ASCENDING KEY C-KEY
               INPUT PROCEDURE IS C-IN
               OUTPUT PROCEDURE IS C-OUT.
           DISPLAY "C1=" RESULT-LINE.
           SORT SD-D ON ASCENDING KEY D-KEY
               INPUT PROCEDURE IS D-IN
               OUTPUT PROCEDURE IS D-OUT.
           DISPLAY "D1=" RESULT-LINE.
           EXIT PROGRAM.
       A-IN SECTION.
       A-IN-PARA.
           MOVE "Q" TO A-KEY.
           RELEASE A-REC.
           MOVE "P" TO A-KEY.
           RELEASE A-REC.
       A-OUT SECTION.
       A-OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM A-RET UNTIL EOF-FLAG = "Y".
           GO TO A-OUT-EXIT.
       A-RET.
           RETURN SD-A AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE A-KEY TO RESULT-LINE (IX:1).
       A-OUT-EXIT.
           EXIT.
       B-IN SECTION.
       B-IN-PARA.
           MOVE "1BBB" TO B-REC.
           RELEASE B-REC.
           MOVE "2CCC" TO B-REC.
           RELEASE B-REC.
       B-OUT SECTION.
       B-OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM B-RET UNTIL EOF-FLAG = "Y".
           GO TO B-OUT-EXIT.
       B-RET.
           RETURN SD-B AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE B-KEY TO RESULT-LINE (IX:1).
       B-OUT-EXIT.
           EXIT.
       C-IN SECTION.
       C-IN-PARA.
           MOVE "ZZZ" TO C-REC.
           MOVE 3 TO C-LEN.
           RELEASE C-REC.
           MOVE "AAAAAA" TO C-REC.
           MOVE 6 TO C-LEN.
           RELEASE C-REC.
           MOVE "MM" TO C-REC.
           MOVE 2 TO C-LEN.
           RELEASE C-REC.
       C-OUT SECTION.
       C-OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM C-RET UNTIL EOF-FLAG = "Y".
           GO TO C-OUT-EXIT.
       C-RET.
           MOVE 0 TO C-LEN.
           RETURN SD-C AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE C-KEY TO RESULT-LINE (IX:1)
               ADD 1 TO IX
               MOVE C-LEN TO RESULT-LINE (IX:1).
       C-OUT-EXIT.
           EXIT.
       D-IN SECTION.
       D-IN-PARA.
           MOVE "YYYYYY" TO D-LONG.
           RELEASE D-LONG.
           MOVE "XX" TO D-SHORT.
           RELEASE D-SHORT.
       D-OUT SECTION.
       D-OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM D-RET UNTIL EOF-FLAG = "Y".
           GO TO D-OUT-EXIT.
       D-RET.
           RETURN SD-D AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE D-KEY TO RESULT-LINE (IX:1).
       D-OUT-EXIT.
           EXIT.
       END PROGRAM G85BF0711.
      *>--- test
      *> id: g85_f26_04
      *> rules: [1985-SR-XI.3.2.3-3]
      *> accept: [85]
      *>---
      *> §1985:XI.3.2.3 SR3 - "One or more record description entries
      *>   must follow the sort-merge file description entry; however,
      *>   no input-output statements may be executed for this sort or
      *>   merge file."
      *>   cite.py: OK  §1985:XI.3.2.3 SR3
      *> The permitted form: SD SRT followed by TWO record descriptions
      *> (SR-A and SR-B), and the file reached only by SORT, RELEASE
      *> and RETURN - never by OPEN, READ, WRITE or CLOSE. A compiler
      *> that rejects a second record under an SD fails to translate.
      *> Supporting rules for the output (not witnessed rows):
      *>   §1985:XI.4.3.4 GR1 "these records automatically share the
      *>   same storage area" (cite.py: OK) - a record built in SR-A is
      *>   seen through SR-B's key SR-K;
      *>   §1985:XI.4.3.4 GR2 "as determined by the keys listed in the
      *>   SORT or MERGE statement" (cite.py: OK).
      *> Derivation, by line: released CC03 (via SR-A), AA01 (via
      *> SR-B), BB02 (via SR-A); ascending on SR-K gives AA01, BB02,
      *> CC03; then DONE 3. If the two records did not share the area,
      *> the SR-A releases would sort on an unset key and the order
      *> would differ.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2604.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "G85F2604.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SR-A PIC X(4).
       01  SR-B.
           05  SR-K PIC X(2).
           05  SR-D PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-R PIC X(4).
       01  WS-EOF PIC 9 VALUE 0.
       01  WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           SORT SRT ON ASCENDING KEY SR-K
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "DONE " WS-CNT-E.
           EXIT PROGRAM.
       IN-P SECTION.
       I-1.
           MOVE "CC03" TO SR-A.
           RELEASE SR-A.
           MOVE "AA" TO SR-K.
           MOVE "01" TO SR-D.
           RELEASE SR-B.
           MOVE "BB02" TO SR-A.
           RELEASE SR-A.
       OUT-P SECTION.
       O-1.
           PERFORM UNTIL WS-EOF = 1
               RETURN SRT INTO WS-R
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-CNT
                       DISPLAY WS-R
               END-RETURN
           END-PERFORM.
       END PROGRAM G85F2604.
      *>--- test
      *> id: pb5827_sd_item_as_advancing_operand_runs
      *> rules: [1985-SR-XI.3.2.3-3, SR-13.4.6.3-4]
      *> accept: [85]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5827G1.
      *> kb/Work PB5827.  §1985:XI.3.2.3 SR3 forbids only that "no
      *> input-output statements may be executed for this sort or merge
      *> file" (cite.py OK).  WRITE OF-REC is a statement for the file
      *> OF1, not for the sort file SW, and its ADVANCING operand needs
      *> only to be an integer item (§1985:VII.4.7.3 SR4: "Identifier-2
      *> must reference an integer data item"), so SW-N, an item of the
      *> record of SW, is a legal operand at 85.  The rule that an SD
      *> record's items appear in an input-output statement only after
      *> FROM or INTO is §2002:13.3.5.2 SR4 and later, so this program is
      *> accepted at 85 alone (the program refused from 2002 is
      *> pb1291-sd-record-advancing).  The program prints WROTE; the
      *> test fails if the compiler refuses the WRITE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb5827sw.tmp".
           SELECT OF1 ASSIGN TO "pb5827of.txt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SW-REC.
           05  SW-N PIC 9.
           05  SW-K PIC X(3).
       FD  OF1.
       01  OF-REC PIC X(4).
       PROCEDURE DIVISION.
       P0.
           MOVE 2 TO SW-N.
           OPEN OUTPUT OF1.
           MOVE "AAAA" TO OF-REC.
           WRITE OF-REC AFTER ADVANCING SW-N LINES.
           CLOSE OF1.
           DISPLAY "WROTE".
           EXIT PROGRAM.
       END PROGRAM PB5827G1.
