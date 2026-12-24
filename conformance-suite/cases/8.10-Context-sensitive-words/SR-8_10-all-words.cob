      *>--- conformance-case
      *> id: SR-8_10-all-words
      *> rules: [SR-8.10-T1.1, SR-8.10-T1.2, SR-8.10-T1.3,
      *>    SR-8.10-T1.10, SR-8.10-T1.14, SR-8.10-T1.20, SR-8.10-T1.22,
      *>    SR-8.10-T2.6, SR-8.10-T3.12, SR-8.10-T3.16, SR-8.10-T3.24,
      *>    SR-8.10-T1.4, SR-8.10-T1.5, SR-8.10-T1.7, SR-8.10-T1.8,
      *>    SR-8.10-T1.12, SR-8.10-T1.16, SR-8.10-T1.18, SR-8.10-T1.19,
      *>    SR-8.10-T1.23, SR-8.10-T1.24, SR-8.10-T1.25, SR-8.10-T1.27,
      *>    SR-8.10-T2.1, SR-8.10-T2.2, SR-8.10-T2.7, SR-8.10-T2.8,
      *>    SR-8.10-T2.10, SR-8.10-T2.11, SR-8.10-T2.12, SR-8.10-T2.13,
      *>    SR-8.10-T2.14, SR-8.10-T2.15, SR-8.10-T2.16, SR-8.10-T2.17,
      *>    SR-8.10-T2.19, SR-8.10-T2.20, SR-8.10-T2.21, SR-8.10-T2.23,
      *>    SR-8.10-T2.26, SR-8.10-T2.27, SR-8.10-T2.28, SR-8.10-T2.18,
      *>    SR-8.10-T1.6, SR-8.10-T1.9, SR-8.10-T1.11, SR-8.10-T1.13,
      *>    SR-8.10-T1.17, SR-8.10-T1.21, SR-8.10-T1.26, SR-8.10-T2.3,
      *>    SR-8.10-T2.4, SR-8.10-T2.5, SR-8.10-T2.9, SR-8.10-T2.22,
      *>    SR-8.10-T2.24, SR-8.10-T2.29, SR-8.10-T2.30, SR-8.10-T3.1,
      *>    SR-8.10-T3.2, SR-8.10-T3.3, SR-8.10-T3.4, SR-8.10-T3.6,
      *>    SR-8.10-T3.8, SR-8.10-T3.11, SR-8.10-T3.14, SR-8.10-T3.17,
      *>    SR-8.10-T3.18, SR-8.10-T3.19, SR-8.10-T3.20, SR-8.10-T3.21,
      *>    SR-8.10-T3.22, SR-8.10-T3.23, SR-8.10-T3.25, SR-8.10-T3.26,
      *>    SR-8.10-T3.27, SR-8.10-T3.28, SR-8.10-T3.30, SR-8.10-T3.31,
      *>    SR-8.10-T4.1, SR-8.10-T4.2, SR-8.10-T3.5, SR-8.10-T3.7,
      *>    SR-8.10-T3.9, SR-8.10-T3.10, SR-8.10-T3.13, SR-8.10-T3.15,
      *>    SR-8.10-T3.29, SR-8.10-T4.3, SR-8.10-T2.25]
      *> accept: {from: 2023}
      *> requires: [A.3-2, A.3-3, A.3-12, A.3-13]
      *> source-format: fixed
      *>---
      *> §2023:8.10. Every context-sensitive word of the 8.10 table is a
      *> user-defined word outside its context: each is declared as a
      *> data item and read back. An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds.
      *> Fails if a word is reserved outside its context (the entry is
      *> refused), or names no item: the word is shown and the count
      *> falls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 SEEN-COUNT PIC 9(3) VALUE 0.
       01 ACTIVATING PIC 9(3) VALUE 1.
       01 ANUM PIC 9(3) VALUE 2.
       01 APPLY PIC 9(3) VALUE 3.
       01 ARITHMETIC PIC 9(3) VALUE 4.
       01 ATTRIBUTE PIC 9(3) VALUE 5.
       01 AUTO PIC 9(3) VALUE 6.
       01 AUTOMATIC PIC 9(3) VALUE 7.
       01 AWAY-FROM-ZERO PIC 9(3) VALUE 8.
       01 BACKGROUND-COLOR PIC 9(3) VALUE 9.
       01 BACKWARD PIC 9(3) VALUE 10.
       01 BELL PIC 9(3) VALUE 11.
       01 BINARY-ENCODING PIC 9(3) VALUE 12.
       01 BLINK PIC 9(3) VALUE 13.
       01 BYTE PIC 9(3) VALUE 14.
       01 BYTE-LENGTH PIC 9(3) VALUE 15.
       01 BYTES PIC 9(3) VALUE 16.
       01 CAPACITY PIC 9(3) VALUE 17.
       01 CENTER PIC 9(3) VALUE 18.
       01 CLASSIFICATION PIC 9(3) VALUE 19.
       01 CURRENT PIC 9(3) VALUE 20.
       01 CYCLE PIC 9(3) VALUE 21.
       01 DECIMAL-ENCODING PIC 9(3) VALUE 22.
       01 ENTRY-CONVENTION PIC 9(3) VALUE 23.
       01 EOL PIC 9(3) VALUE 24.
       01 EOS PIC 9(3) VALUE 25.
       01 ERASE PIC 9(3) VALUE 26.
       01 EXPANDS PIC 9(3) VALUE 27.
       01 FLOAT-BINARY PIC 9(3) VALUE 28.
       01 FLOAT-DECIMAL PIC 9(3) VALUE 29.
       01 FOREGROUND-COLOR PIC 9(3) VALUE 30.
       01 FOREVER PIC 9(3) VALUE 31.
       01 FULL PIC 9(3) VALUE 32.
       01 HEX PIC 9(3) VALUE 33.
       01 HIGH-ORDER-LEFT PIC 9(3) VALUE 34.
       01 HIGH-ORDER-RIGHT PIC 9(3) VALUE 35.
       01 HIGHLIGHT PIC 9(3) VALUE 36.
       01 IGNORING PIC 9(3) VALUE 37.
       01 IMPLEMENTS PIC 9(3) VALUE 38.
       01 INITIALIZED PIC 9(3) VALUE 39.
       01 INTERMEDIATE PIC 9(3) VALUE 40.
       01 INTRINSIC PIC 9(3) VALUE 41.
       01 LC_ALL PIC 9(3) VALUE 42.
       01 LC_COLLATE PIC 9(3) VALUE 43.
       01 LC_CTYPE PIC 9(3) VALUE 44.
       01 LC_MESSAGES PIC 9(3) VALUE 45.
       01 LC_MONETARY PIC 9(3) VALUE 46.
       01 LC_NUMERIC PIC 9(3) VALUE 47.
       01 LC_TIME PIC 9(3) VALUE 48.
       01 LOWLIGHT PIC 9(3) VALUE 49.
       01 MANUAL PIC 9(3) VALUE 50.
       01 MULTIPLE PIC 9(3) VALUE 51.
       01 NAT PIC 9(3) VALUE 52.
       01 NEAREST-AWAY-FROM-ZERO PIC 9(3) VALUE 53.
       01 NEAREST-EVEN PIC 9(3) VALUE 54.
       01 NEAREST-TOWARD-ZERO PIC 9(3) VALUE 55.
       01 NONE PIC 9(3) VALUE 56.
       01 NORMAL PIC 9(3) VALUE 57.
       01 NUMBERS PIC 9(3) VALUE 58.
       01 ONLY PIC 9(3) VALUE 59.
       01 PARAGRAPH PIC 9(3) VALUE 60.
       01 PREFIXED PIC 9(3) VALUE 61.
       01 PREVIOUS PIC 9(3) VALUE 62.
       01 PROHIBITED PIC 9(3) VALUE 63.
       01 RECURSIVE PIC 9(3) VALUE 64.
       01 RELATION PIC 9(3) VALUE 65.
       01 REQUIRED PIC 9(3) VALUE 66.
       01 REVERSE-VIDEO PIC 9(3) VALUE 67.
       01 ROUNDING PIC 9(3) VALUE 68.
       01 SECONDS PIC 9(3) VALUE 69.
       01 SECURE PIC 9(3) VALUE 70.
       01 SHORT PIC 9(3) VALUE 71.
       01 SIGNED PIC 9(3) VALUE 72.
       01 STACK PIC 9(3) VALUE 73.
       01 STANDARD-BINARY PIC 9(3) VALUE 74.
       01 STANDARD-DECIMAL PIC 9(3) VALUE 75.
       01 STATEMENT PIC 9(3) VALUE 76.
       01 STEP PIC 9(3) VALUE 77.
       01 STRONG PIC 9(3) VALUE 78.
       01 STRUCTURE PIC 9(3) VALUE 79.
       01 SYMBOL PIC 9(3) VALUE 80.
       01 TOP-LEVEL PIC 9(3) VALUE 81.
       01 TOWARD-GREATER PIC 9(3) VALUE 82.
       01 TOWARD-LESSER PIC 9(3) VALUE 83.
       01 TRUNCATION PIC 9(3) VALUE 84.
       01 UCS-4 PIC 9(3) VALUE 85.
       01 UNDERLINE PIC 9(3) VALUE 86.
       01 UNSIGNED PIC 9(3) VALUE 87.
       01 UTF-16 PIC 9(3) VALUE 88.
       01 UTF-8 PIC 9(3) VALUE 89.
       01 YYYYDDD PIC 9(3) VALUE 90.
       01 YYYYMMDD PIC 9(3) VALUE 91.
       PROCEDURE DIVISION.
       MAIN-P.
           IF ACTIVATING = 1
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "ACTIVATING"
           END-IF.
           IF ANUM = 2
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "ANUM"
           END-IF.
           IF APPLY = 3
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "APPLY"
           END-IF.
           IF ARITHMETIC = 4
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "ARITHMETIC"
           END-IF.
           IF ATTRIBUTE = 5
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "ATTRIBUTE"
           END-IF.
           IF AUTO = 6
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "AUTO"
           END-IF.
           IF AUTOMATIC = 7
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "AUTOMATIC"
           END-IF.
           IF AWAY-FROM-ZERO = 8
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "AWAY-FROM-ZERO"
           END-IF.
           IF BACKGROUND-COLOR = 9
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "BACKGROUND-COLOR"
           END-IF.
           IF BACKWARD = 10
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "BACKWARD"
           END-IF.
           IF BELL = 11
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "BELL"
           END-IF.
           IF BINARY-ENCODING = 12
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "BINARY-ENCODING"
           END-IF.
           IF BLINK = 13
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "BLINK"
           END-IF.
           IF BYTE = 14
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "BYTE"
           END-IF.
           IF BYTE-LENGTH = 15
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "BYTE-LENGTH"
           END-IF.
           IF BYTES = 16
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "BYTES"
           END-IF.
           IF CAPACITY = 17
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "CAPACITY"
           END-IF.
           IF CENTER = 18
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "CENTER"
           END-IF.
           IF CLASSIFICATION = 19
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "CLASSIFICATION"
           END-IF.
           IF CURRENT = 20
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "CURRENT"
           END-IF.
           IF CYCLE = 21
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "CYCLE"
           END-IF.
           IF DECIMAL-ENCODING = 22
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "DECIMAL-ENCODING"
           END-IF.
           IF ENTRY-CONVENTION = 23
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "ENTRY-CONVENTION"
           END-IF.
           IF EOL = 24
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EOL"
           END-IF.
           IF EOS = 25
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EOS"
           END-IF.
           IF ERASE = 26
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "ERASE"
           END-IF.
           IF EXPANDS = 27
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "EXPANDS"
           END-IF.
           IF FLOAT-BINARY = 28
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "FLOAT-BINARY"
           END-IF.
           IF FLOAT-DECIMAL = 29
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "FLOAT-DECIMAL"
           END-IF.
           IF FOREGROUND-COLOR = 30
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "FOREGROUND-COLOR"
           END-IF.
           IF FOREVER = 31
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "FOREVER"
           END-IF.
           IF FULL = 32
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "FULL"
           END-IF.
           IF HEX = 33
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "HEX"
           END-IF.
           IF HIGH-ORDER-LEFT = 34
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "HIGH-ORDER-LEFT"
           END-IF.
           IF HIGH-ORDER-RIGHT = 35
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "HIGH-ORDER-RIGHT"
           END-IF.
           IF HIGHLIGHT = 36
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "HIGHLIGHT"
           END-IF.
           IF IGNORING = 37
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "IGNORING"
           END-IF.
           IF IMPLEMENTS = 38
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "IMPLEMENTS"
           END-IF.
           IF INITIALIZED = 39
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "INITIALIZED"
           END-IF.
           IF INTERMEDIATE = 40
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "INTERMEDIATE"
           END-IF.
           IF INTRINSIC = 41
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "INTRINSIC"
           END-IF.
           IF LC_ALL = 42
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "LC_ALL"
           END-IF.
           IF LC_COLLATE = 43
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "LC_COLLATE"
           END-IF.
           IF LC_CTYPE = 44
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "LC_CTYPE"
           END-IF.
           IF LC_MESSAGES = 45
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "LC_MESSAGES"
           END-IF.
           IF LC_MONETARY = 46
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "LC_MONETARY"
           END-IF.
           IF LC_NUMERIC = 47
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "LC_NUMERIC"
           END-IF.
           IF LC_TIME = 48
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "LC_TIME"
           END-IF.
           IF LOWLIGHT = 49
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "LOWLIGHT"
           END-IF.
           IF MANUAL = 50
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "MANUAL"
           END-IF.
           IF MULTIPLE = 51
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "MULTIPLE"
           END-IF.
           IF NAT = 52
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "NAT"
           END-IF.
           IF NEAREST-AWAY-FROM-ZERO = 53
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "NEAREST-AWAY-FROM-ZERO"
           END-IF.
           IF NEAREST-EVEN = 54
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "NEAREST-EVEN"
           END-IF.
           IF NEAREST-TOWARD-ZERO = 55
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "NEAREST-TOWARD-ZERO"
           END-IF.
           IF NONE = 56
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "NONE"
           END-IF.
           IF NORMAL = 57
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "NORMAL"
           END-IF.
           IF NUMBERS = 58
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "NUMBERS"
           END-IF.
           IF ONLY = 59
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "ONLY"
           END-IF.
           IF PARAGRAPH = 60
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "PARAGRAPH"
           END-IF.
           IF PREFIXED = 61
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "PREFIXED"
           END-IF.
           IF PREVIOUS = 62
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "PREVIOUS"
           END-IF.
           IF PROHIBITED = 63
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "PROHIBITED"
           END-IF.
           IF RECURSIVE = 64
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "RECURSIVE"
           END-IF.
           IF RELATION = 65
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "RELATION"
           END-IF.
           IF REQUIRED = 66
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "REQUIRED"
           END-IF.
           IF REVERSE-VIDEO = 67
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "REVERSE-VIDEO"
           END-IF.
           IF ROUNDING = 68
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "ROUNDING"
           END-IF.
           IF SECONDS = 69
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "SECONDS"
           END-IF.
           IF SECURE = 70
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "SECURE"
           END-IF.
           IF SHORT = 71
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "SHORT"
           END-IF.
           IF SIGNED = 72
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "SIGNED"
           END-IF.
           IF STACK = 73
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "STACK"
           END-IF.
           IF STANDARD-BINARY = 74
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "STANDARD-BINARY"
           END-IF.
           IF STANDARD-DECIMAL = 75
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "STANDARD-DECIMAL"
           END-IF.
           IF STATEMENT = 76
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "STATEMENT"
           END-IF.
           IF STEP = 77
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "STEP"
           END-IF.
           IF STRONG = 78
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "STRONG"
           END-IF.
           IF STRUCTURE = 79
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "STRUCTURE"
           END-IF.
           IF SYMBOL = 80
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "SYMBOL"
           END-IF.
           IF TOP-LEVEL = 81
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "TOP-LEVEL"
           END-IF.
           IF TOWARD-GREATER = 82
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "TOWARD-GREATER"
           END-IF.
           IF TOWARD-LESSER = 83
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "TOWARD-LESSER"
           END-IF.
           IF TRUNCATION = 84
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "TRUNCATION"
           END-IF.
           IF UCS-4 = 85
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "UCS-4"
           END-IF.
           IF UNDERLINE = 86
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "UNDERLINE"
           END-IF.
           IF UNSIGNED = 87
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "UNSIGNED"
           END-IF.
           IF UTF-16 = 88
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "UTF-16"
           END-IF.
           IF UTF-8 = 89
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "UTF-8"
           END-IF.
           IF YYYYDDD = 90
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "YYYYDDD"
           END-IF.
           IF YYYYMMDD = 91
               ADD 1 TO SEEN-COUNT
           ELSE
               DISPLAY "YYYYMMDD"
           END-IF.
           MOVE SEEN-COUNT TO ED.
           DISPLAY "WORDS=" ED.
           STOP RUN.
