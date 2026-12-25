      *>--- conformance-case
      *> id: classification_of_the_system_default_locale
      *> rules: [GR-12.3.6.4-5, 2014-GR-12.3.5.3-5,
      *>    2002-GR-12.2.5.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> default-locales: {user: SUITE-OTHER-LC-CTYPE, system:
      *>    SUITE-LOCALE}
      *> source-format: fixed
      *>---
      *> §2023:12.3.6.4 GR5 c, h (§2014:12.3.5.3 GR5, §2002:12.2.5.3
      *> GR5): "If SYSTEM-DEFAULT is specified as locale-phrase-1, the
      *> initial alphanumeric character classification is the character
      *> classification associated with the system default locale", and
      *> the same of locale-phrase-2 and the national one.
      *> The run has two default locales. The user default one, which is
      *> current when the run unit begins too, and the system default
      *> one map the letters differently, in UPPER-CASE and in
      *> LOWER-CASE: the harness promises it. CLSYNS and CLSYNU name the
      *> two locales and give the measure; CLSYSD specifies
      *> SYSTEM-DEFAULT twice, CLSYSM for the alphanumeric
      *> classification only, CLSYUS for the national one only.
      *> Fails if a compiler takes the current or the user default
      *> locale for SYSTEM-DEFAULT, in either place, or the phrase of
      *> one class for the other. The letters are the locales' and not
      *> shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSYMN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MS.
           05  MS-A PIC X(120).
           05  MS-N.
               10  MS-NU PIC N(60).
               10  MS-NL PIC N(60).
       01  MU.
           05  MU-A PIC X(120).
           05  MU-N.
               10  MU-NU PIC N(60).
               10  MU-NL PIC N(60).
       01  MR.
           05  MR-A PIC X(120).
           05  MR-N.
               10  MR-NU PIC N(60).
               10  MR-NL PIC N(60).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CLSYNS" USING MS
           CALL "CLSYNU" USING MU
           DISPLAY "SYSTEM-DEFAULT SYSTEM-DEFAULT"
           CALL "CLSYSD" USING MR
           PERFORM WHICH-P
           DISPLAY "SYSTEM-DEFAULT USER-DEFAULT"
           CALL "CLSYSM" USING MR
           PERFORM WHICH-P
           DISPLAY "USER-DEFAULT SYSTEM-DEFAULT"
           CALL "CLSYUS" USING MR
           PERFORM WHICH-P
           STOP RUN.
       WHICH-P.
           EVALUATE TRUE
               WHEN MS-A = MU-A DISPLAY "  THE LOCALES AGREE"
               WHEN MR-A = MS-A DISPLAY "  ALPHANUMERIC SYSTEM"
               WHEN MR-A = MU-A DISPLAY "  ALPHANUMERIC USER"
               WHEN OTHER DISPLAY "  ALPHANUMERIC NEITHER"
           END-EVALUATE
           EVALUATE TRUE
               WHEN MS-NU = MU-NU DISPLAY "  THE LOCALES AGREE"
               WHEN MR-NU = MS-NU AND MR-NL = MS-NL
                   DISPLAY "  NATIONAL SYSTEM"
               WHEN MR-NU = MU-NU AND MR-NL = MU-NL
                   DISPLAY "  NATIONAL USER"
               WHEN OTHER DISPLAY "  NATIONAL NEITHER"
           END-EVALUATE.
       END PROGRAM CLSYMN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSYNS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS LX LX.
       SPECIAL-NAMES.
           LOCALE LX IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LOW-A PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01  UPP-A PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01  LOW-N PIC N(26) VALUE N"abcdefghijklmnopqrstuvwxyz".
       01  UPP-N PIC N(26) VALUE N"ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       LINKAGE SECTION.
       01  M.
           05  M-A.
               10  M-U PIC X(60).
               10  M-L PIC X(60).
           05  M-N.
               10  M-NU PIC N(60).
               10  M-NL PIC N(60).
       PROCEDURE DIVISION USING M.
       SUB-P.
           MOVE FUNCTION UPPER-CASE (LOW-A) TO M-U
           MOVE FUNCTION LOWER-CASE (UPP-A) TO M-L
           MOVE FUNCTION UPPER-CASE (LOW-N) TO M-NU
           MOVE FUNCTION LOWER-CASE (UPP-N) TO M-NL
           GOBACK.
       END PROGRAM CLSYNS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSYNU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS LX LX.
       SPECIAL-NAMES.
           LOCALE LX IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LOW-A PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01  UPP-A PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01  LOW-N PIC N(26) VALUE N"abcdefghijklmnopqrstuvwxyz".
       01  UPP-N PIC N(26) VALUE N"ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       LINKAGE SECTION.
       01  M.
           05  M-A.
               10  M-U PIC X(60).
               10  M-L PIC X(60).
           05  M-N.
               10  M-NU PIC N(60).
               10  M-NL PIC N(60).
       PROCEDURE DIVISION USING M.
       SUB-P.
           MOVE FUNCTION UPPER-CASE (LOW-A) TO M-U
           MOVE FUNCTION LOWER-CASE (UPP-A) TO M-L
           MOVE FUNCTION UPPER-CASE (LOW-N) TO M-NU
           MOVE FUNCTION LOWER-CASE (UPP-N) TO M-NL
           GOBACK.
       END PROGRAM CLSYNU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSYSD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT SYSTEM-DEFAULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LOW-A PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01  UPP-A PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01  LOW-N PIC N(26) VALUE N"abcdefghijklmnopqrstuvwxyz".
       01  UPP-N PIC N(26) VALUE N"ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       LINKAGE SECTION.
       01  M.
           05  M-A.
               10  M-U PIC X(60).
               10  M-L PIC X(60).
           05  M-N.
               10  M-NU PIC N(60).
               10  M-NL PIC N(60).
       PROCEDURE DIVISION USING M.
       SUB-P.
           MOVE FUNCTION UPPER-CASE (LOW-A) TO M-U
           MOVE FUNCTION LOWER-CASE (UPP-A) TO M-L
           MOVE FUNCTION UPPER-CASE (LOW-N) TO M-NU
           MOVE FUNCTION LOWER-CASE (UPP-N) TO M-NL
           GOBACK.
       END PROGRAM CLSYSD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSYSM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT USER-DEFAULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LOW-A PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01  UPP-A PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01  LOW-N PIC N(26) VALUE N"abcdefghijklmnopqrstuvwxyz".
       01  UPP-N PIC N(26) VALUE N"ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       LINKAGE SECTION.
       01  M.
           05  M-A.
               10  M-U PIC X(60).
               10  M-L PIC X(60).
           05  M-N.
               10  M-NU PIC N(60).
               10  M-NL PIC N(60).
       PROCEDURE DIVISION USING M.
       SUB-P.
           MOVE FUNCTION UPPER-CASE (LOW-A) TO M-U
           MOVE FUNCTION LOWER-CASE (UPP-A) TO M-L
           MOVE FUNCTION UPPER-CASE (LOW-N) TO M-NU
           MOVE FUNCTION LOWER-CASE (UPP-N) TO M-NL
           GOBACK.
       END PROGRAM CLSYSM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSYUS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS USER-DEFAULT SYSTEM-DEFAULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LOW-A PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01  UPP-A PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01  LOW-N PIC N(26) VALUE N"abcdefghijklmnopqrstuvwxyz".
       01  UPP-N PIC N(26) VALUE N"ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       LINKAGE SECTION.
       01  M.
           05  M-A.
               10  M-U PIC X(60).
               10  M-L PIC X(60).
           05  M-N.
               10  M-NU PIC N(60).
               10  M-NL PIC N(60).
       PROCEDURE DIVISION USING M.
       SUB-P.
           MOVE FUNCTION UPPER-CASE (LOW-A) TO M-U
           MOVE FUNCTION LOWER-CASE (UPP-A) TO M-L
           MOVE FUNCTION UPPER-CASE (LOW-N) TO M-NU
           MOVE FUNCTION LOWER-CASE (UPP-N) TO M-NL
           GOBACK.
       END PROGRAM CLSYUS.
