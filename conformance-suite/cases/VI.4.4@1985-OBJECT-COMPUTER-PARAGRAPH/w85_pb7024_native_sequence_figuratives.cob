      *>--- conformance-case
      *> id: w85_pb7024_native_sequence_figuratives
      *> rules: [1985-GR-VI.4.4.4-6, 1985-SR-VI.4.5.3-4, 1985-GR-VI.4.5.4-7, 1985-GR-VI.4.5.4-8, 1985-GR-VI.4.5.4-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable witness of the native default
      *> and of the characters SPECIAL-NAMES names by native place.
      *> No line shows a native place: each compares a character with
      *> itself reached two ways, or reads a place a literal fixes.
      *> W85NAT has no PROGRAM COLLATING SEQUENCE clause, so "the
      *> program collating sequence is the native collating sequence"
      *> (§1985:VI.4.4.4 GR6).
      *>   SORT-AGREE: SORT of B A with no phrase (the program
      *>   sequence, §1985:VI.4.4.4 GR8) and SORT with COLLATING
      *>   SEQUENCE IS NAT, NAT IS NATIVE (§1985:VI.4.5.4 GR4b), must
      *>   return the same first key, whatever the native order is.
      *>   REL-AGREE: the relation A < B (GR7a, program sequence) must
      *>   agree with that native SORT's order.
      *>   W85NAT moves HIGH-VALUE and LOW-VALUE, the highest and
      *>   lowest characters of its (native) sequence (§1985:VI.4.5.4
      *>   GR5, GR6), to WH and WL and passes them to W85HV.
      *> W85HV: ALPHABET HV1 IS HIGH-VALUE, the character with "the
      *>   highest ... position ... in the native collating sequence"
      *>   (§1985:VI.4.5.4 GR7), is its program collating sequence, so
      *>   that character is place 1 and every other follows. Its
      *>   LOW-VALUE is "The character that has the lowest ordinal
      *>   position in the program collating sequence" (GR6): the
      *>   native highest, the very character in WH. HV-LIT: LH =
      *>   LOW-VALUE. HV-FIRST: LH < LL (the native lowest is another
      *>   character, unlisted, so it follows place 1).
      *> W85SY: ALPHABET N1 IS 1 names native ordinal 1 (GR4d 1a;
      *>   §1985:VI.4.5.3 SR4a, 1 lies in every native set's range) and
      *>   is the program sequence; SONE IS 1 without IN is the same
      *>   native ordinal 1 (GR8), so SONE moved to X1 equals that
      *>   program's LOW-VALUE: SYM-NATIVE. AL2 IS "Q" "R" ALSO "T" "S"
      *>   as a character code set gives Q ordinal 1, R and T 2, S 3;
      *>   S1 S2 S3 ARE 1 2 3 IN AL2 are Q, R ("only literal-1 is used
      *>   to represent the character", GR4d 6) and S (GR8), each held
      *>   as the native character (GR9): SYM-IN=QRS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85NAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "W85NATWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WH PIC X VALUE SPACE.
       01  WL PIC X VALUE SPACE.
       01  F1 PIC X VALUE SPACE.
       01  F2 PIC X VALUE SPACE.
       01  FIRST-KEY PIC X VALUE SPACE.
       01  GOT-ONE PIC X VALUE "N".
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SFILE ON ASCENDING KEY SKEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           MOVE FIRST-KEY TO F1.
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS NAT
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           MOVE FIRST-KEY TO F2.
           IF F1 = F2
               DISPLAY "SORT-AGREE YES"
           ELSE
               DISPLAY "SORT-AGREE NO".
           IF (WA < WB AND F2 = "A") OR (WB < WA AND F2 = "B")
               DISPLAY "REL-AGREE YES"
           ELSE
               DISPLAY "REL-AGREE NO".
           MOVE HIGH-VALUE TO WH.
           MOVE LOW-VALUE TO WL.
           CALL "W85HV" USING WH WL.
           CALL "W85SY".
           STOP RUN.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "B" TO SKEY.
           RELEASE SREC.
           MOVE "A" TO SKEY.
           RELEASE SREC.
       OUT-PROC SECTION.
       OUT-PARA.
           MOVE "N" TO GOT-ONE.
           MOVE "N" TO EOF-FLAG.
           PERFORM RET-PARA UNTIL EOF-FLAG = "Y".
           GO TO OUT-EXIT.
       RET-PARA.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N" AND GOT-ONE = "N"
               MOVE SKEY TO FIRST-KEY
               MOVE "Y" TO GOT-ONE.
       OUT-EXIT.
           EXIT.
       END PROGRAM W85NAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85HV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS HV1.
       SPECIAL-NAMES.
           ALPHABET HV1 IS HIGH-VALUE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LH PIC X.
       01  LL PIC X.
       PROCEDURE DIVISION USING LH LL.
       HV-PARA.
           IF LH = LOW-VALUE
               DISPLAY "HV-LIT YES"
           ELSE
               DISPLAY "HV-LIT NO".
           IF LH < LL
               DISPLAY "HV-FIRST YES"
           ELSE
               DISPLAY "HV-FIRST NO".
           EXIT PROGRAM.
       END PROGRAM W85HV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS N1.
       SPECIAL-NAMES.
           ALPHABET N1 IS 1
           ALPHABET AL2 IS "Q" "R" ALSO "T" "S"
           SYMBOLIC CHARACTERS SONE IS 1
           SYMBOLIC CHARACTERS S1 S2 S3 ARE 1 2 3 IN AL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE SPACE.
       01  G3.
           05  G3-1 PIC X VALUE SPACE.
           05  G3-2 PIC X VALUE SPACE.
           05  G3-3 PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       SY-PARA.
           MOVE SONE TO X1.
           IF X1 = LOW-VALUE
               DISPLAY "SYM-NATIVE YES"
           ELSE
               DISPLAY "SYM-NATIVE NO".
           MOVE S1 TO G3-1.
           MOVE S2 TO G3-2.
           MOVE S3 TO G3-3.
           DISPLAY "SYM-IN=" G3.
           EXIT PROGRAM.
       END PROGRAM W85SY.
