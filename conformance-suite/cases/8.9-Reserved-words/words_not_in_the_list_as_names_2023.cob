      *>--- conformance-case
      *> id: words_not_in_the_list_as_names_2023
      *> rules: [SR-8.9-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.9 "The following is the list of reserved words". A
      *> word that is not in the list, nor context-sensitive, may be a
      *> user-defined word (§2023:8.3.2.1). The words below are those
      *> that the list of 1985, 2002 or 2014 has and the list of 2023
      *> has not. Each is a data-name here; word n receives n, and the
      *> group then holds the numbers in order.
      *> Fails if the list of an edition before this one is used: a
      *> word of it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ALL-WORDS.
           05  ALTER PIC X(3).
           05  AUTHOR PIC X(3).
           05  CD PIC X(3).
           05  CLOCK-UNITS PIC X(3).
           05  COBOL PIC X(3).
           05  COMMUNICATION PIC X(3).
           05  DATE-COMPILED PIC X(3).
           05  DATE-WRITTEN PIC X(3).
           05  DEBUG-CONTENTS PIC X(3).
           05  DEBUG-ITEM PIC X(3).
           05  DEBUG-LINE PIC X(3).
           05  DEBUG-NAME PIC X(3).
           05  DEBUG-SUB-1 PIC X(3).
           05  DEBUG-SUB-2 PIC X(3).
           05  DEBUG-SUB-3 PIC X(3).
           05  DEBUGGING PIC X(3).
           05  DISABLE PIC X(3).
           05  EGI PIC X(3).
           05  EMI PIC X(3).
           05  ENABLE PIC X(3).
           05  ENTER PIC X(3).
           05  ESI PIC X(3).
           05  EVERY PIC X(3).
           05  INSTALLATION PIC X(3).
           05  LABEL PIC X(3).
           05  MEMORY PIC X(3).
           05  MESSAGE PIC X(3).
           05  METHOD PIC X(3).
           05  MODULES PIC X(3).
           05  MULTIPLE PIC X(3).
           05  PADDING PIC X(3).
           05  POSITION PIC X(3).
           05  PROCEDURES PIC X(3).
           05  PROCEED PIC X(3).
           05  PURGE PIC X(3).
           05  QUEUE PIC X(3).
           05  REFERENCES PIC X(3).
           05  RERUN PIC X(3).
           05  REVERSED PIC X(3).
           05  SECURITY PIC X(3).
           05  SEGMENT PIC X(3).
           05  SEGMENT-LIMIT PIC X(3).
           05  SUB-QUEUE-1 PIC X(3).
           05  SUB-QUEUE-2 PIC X(3).
           05  SUB-QUEUE-3 PIC X(3).
           05  TAPE PIC X(3).
           05  TERMINAL PIC X(3).
           05  TEXT PIC X(3).
           05  WORDS PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO ALL-WORDS
           MOVE "01" TO ALTER
           MOVE "02" TO AUTHOR
           MOVE "03" TO CD
           MOVE "04" TO CLOCK-UNITS
           MOVE "05" TO COBOL
           MOVE "06" TO COMMUNICATION
           MOVE "07" TO DATE-COMPILED
           MOVE "08" TO DATE-WRITTEN
           MOVE "09" TO DEBUG-CONTENTS
           MOVE "10" TO DEBUG-ITEM
           MOVE "11" TO DEBUG-LINE
           MOVE "12" TO DEBUG-NAME
           MOVE "13" TO DEBUG-SUB-1
           MOVE "14" TO DEBUG-SUB-2
           MOVE "15" TO DEBUG-SUB-3
           MOVE "16" TO DEBUGGING
           MOVE "17" TO DISABLE
           MOVE "18" TO EGI
           MOVE "19" TO EMI
           MOVE "20" TO ENABLE
           MOVE "21" TO ENTER
           MOVE "22" TO ESI
           MOVE "23" TO EVERY
           MOVE "24" TO INSTALLATION
           MOVE "25" TO LABEL
           MOVE "26" TO MEMORY
           MOVE "27" TO MESSAGE
           MOVE "28" TO METHOD
           MOVE "29" TO MODULES
           MOVE "30" TO MULTIPLE
           MOVE "31" TO PADDING
           MOVE "32" TO POSITION
           MOVE "33" TO PROCEDURES
           MOVE "34" TO PROCEED
           MOVE "35" TO PURGE
           MOVE "36" TO QUEUE
           MOVE "37" TO REFERENCES
           MOVE "38" TO RERUN
           MOVE "39" TO REVERSED
           MOVE "40" TO SECURITY
           MOVE "41" TO SEGMENT
           MOVE "42" TO SEGMENT-LIMIT
           MOVE "43" TO SUB-QUEUE-1
           MOVE "44" TO SUB-QUEUE-2
           MOVE "45" TO SUB-QUEUE-3
           MOVE "46" TO TAPE
           MOVE "47" TO TERMINAL
           MOVE "48" TO TEXT
           MOVE "49" TO WORDS
           DISPLAY ALL-WORDS (1:42)
           DISPLAY ALL-WORDS (43:42)
           DISPLAY ALL-WORDS (85:42)
           DISPLAY ALL-WORDS (127:21)
           STOP RUN.
