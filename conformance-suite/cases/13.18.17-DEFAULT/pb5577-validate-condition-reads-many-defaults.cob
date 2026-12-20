      *>--- conformance-case
      *> id: pb5577-validate-condition-reads-many-defaults
      *> rules: [GR-13.18.17.4-1, GR-13.18.63.4-27, GR-13.18.31.4-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.4 GR1 (§2002:13.16.16.3 GR1): a reference
      *> the WHEN phrase (§2023:13.18.63.4 GR27) or the INVALID clause
      *> (§2023:13.18.31.4 GR3) makes to an element of the operand
      *> reads the default value where stage one established one, and
      *> the content otherwise. Here one simple condition reads twenty
      *> such elements, each of which may or may not read its default:
      *> each reference reads its own default or content, so the
      *> condition is as large as the twenty references it makes.
      *> Q20's DEFAULT clause gives 9; Q01 to Q19 have none, so their
      *> default is the implicit INITIALIZE value, zero (GR3).
      *> Run 1: the sum is 46, valid, and KIND "A" suits its entry.
      *> Run 2: Q20 "X" is invalid on format and reads as 9: the sum
      *>   is 51, so TOT is invalid on relation, and the WHEN phrase
      *>   is false, so KIND's entry is omitted (GR27).
      *> Run 3: the sum is 46 and KIND "B" is invalid on content.
      *> Run 4: Q01 "X" is invalid on format and reads as 0: the sum
      *>   is 49, so TOT is valid and KIND "B" is invalid on content.
      *> One USE procedure is selected per VALIDATE: "The exception
      *> condition that is used to determine which USE statement to
      *> select is the first one that occurs in the order of
      *> evaluation of the statement" (§2023:14.9.49.4 GR11;
      *> §2002:14.8.45.3 GR11), and stage five sets format, then
      *> content, then relation (§2023:14.9.50.4 GR6e;
      *> §2002:14.8.46.3 GR6). So at every edition runs 2 and 4
      *> show only EC-VALIDATE-FORMAT and run 3 EC-VALIDATE-CONTENT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  Q01       PIC 9.
           05  Q02       PIC 9.
           05  Q03       PIC 9.
           05  Q04       PIC 9.
           05  Q05       PIC 9.
           05  Q06       PIC 9.
           05  Q07       PIC 9.
           05  Q08       PIC 9.
           05  Q09       PIC 9.
           05  Q10       PIC 9.
           05  Q11       PIC 9.
           05  Q12       PIC 9.
           05  Q13       PIC 9.
           05  Q14       PIC 9.
           05  Q15       PIC 9.
           05  Q16       PIC 9.
           05  Q17       PIC 9.
           05  Q18       PIC 9.
           05  Q19       PIC 9.
           05  Q20       PIC 9 DEFAULT 9.
           05  TOT       PIC X INVALID WHEN
                   Q01 + Q02 + Q03 + Q04 + Q05 + Q06 + Q07 + Q08
                 + Q09 + Q10 + Q11 + Q12 + Q13 + Q14 + Q15 + Q16
                 + Q17 + Q18 + Q19 + Q20 > 50.
           05  KIND      PIC X.
               88  VALUE "A" VALID WHEN FUNCTION SUM (Q01 Q02 Q03
                   Q04 Q05 Q06 Q07 Q08 Q09 Q10 Q11 Q12 Q13 Q14 Q15
                   Q16 Q17 Q18 Q19 Q20) < 50.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  EC-VALIDATE-FORMAT".
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  EC-VALIDATE-RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 sum 46"
           MOVE "22222222222222222264TA" TO REC
           VALIDATE REC
           DISPLAY "2 Q20 not numeric, KIND B"
           MOVE "2222222222222222226XTB" TO REC
           VALIDATE REC
           DISPLAY "3 sum 46, KIND B"
           MOVE "22222222222222222264TB" TO REC
           VALIDATE REC
           DISPLAY "4 Q01 not numeric, KIND B"
           MOVE "X2222222222222222269TB" TO REC
           VALIDATE REC
           STOP RUN.
