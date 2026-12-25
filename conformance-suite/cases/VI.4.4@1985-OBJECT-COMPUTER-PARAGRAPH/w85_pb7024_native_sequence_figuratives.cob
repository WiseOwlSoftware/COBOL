      *>--- conformance-case
      *> id: w85_pb7024_native_sequence_figuratives
      *> rules: [1985-GR-VI.4.4.4-6, 1985-SR-VI.4.5.3-4,
      *>    1985-GR-VI.4.5.4-7, 1985-GR-VI.4.5.4-8, 1985-GR-VI.4.5.4-9,
      *>    1985-GR-VI.4.5.4-4, 1985-FMT-VI.4.5.2]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable witness of the native default
      *> and of the characters SPECIAL-NAMES names by native place.
      *> No line shows a native place: each compares a character with
      *> itself reached two ways, or shows a place a literal fixes.
      *> W85NAT has no PROGRAM COLLATING SEQUENCE clause, so "the
      *> program collating sequence is the native collating sequence"
      *> (§1985:VI.4.4.4 GR6). It moves its HIGH-VALUE and LOW-VALUE,
      *> the highest and lowest characters of that sequence
      *> (§1985:VI.4.5.4 GR5, GR6), to WH and WL and passes them on.
      *> W85NV: its program sequence is NAT, NAT IS NATIVE, "the native
      *>   collating sequence" (§1985:VI.4.5.4 GR4b), so its own
      *>   HIGH-VALUE and LOW-VALUE are the same two characters:
      *>   NAT-HIGH, NAT-LOW. They differ if W85NAT's default were not
      *>   the native sequence.
      *> W85HV: ALPHABET HV1 IS HIGH-VALUE, the character with "the
      *>   highest ... position ... in the native collating sequence"
      *>   (§1985:VI.4.5.4 GR7), is its program collating sequence, so
      *>   that character is place 1. Its LOW-VALUE is "The character
      *>   that has the lowest ordinal position in the program
      *>   collating sequence" (GR6): the native highest, the very
      *>   character in WH. HV-LIT: LH = LOW-VALUE.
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
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WH PIC X VALUE SPACE.
       01  WL PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE HIGH-VALUE TO WH.
           MOVE LOW-VALUE TO WL.
           CALL "W85NV" USING WH WL.
           CALL "W85HV" USING WH.
           CALL "W85SY".
           STOP RUN.
       END PROGRAM W85NAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85NV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS NAT.
       SPECIAL-NAMES.
           ALPHABET NAT IS NATIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  NH PIC X.
       01  NL PIC X.
       PROCEDURE DIVISION USING NH NL.
       NV-PARA.
           IF NH = HIGH-VALUE
               DISPLAY "NAT-HIGH YES"
           ELSE
               DISPLAY "NAT-HIGH NO".
           IF NL = LOW-VALUE
               DISPLAY "NAT-LOW YES"
           ELSE
               DISPLAY "NAT-LOW NO".
           EXIT PROGRAM.
       END PROGRAM W85NV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85HV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS HV1.
       SPECIAL-NAMES.
           ALPHABET HV1 IS HIGH-VALUE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LH PIC X.
       PROCEDURE DIVISION USING LH.
       HV-PARA.
           IF LH = LOW-VALUE
               DISPLAY "HV-LIT YES"
           ELSE
               DISPLAY "HV-LIT NO".
           EXIT PROGRAM.
       END PROGRAM W85HV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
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
