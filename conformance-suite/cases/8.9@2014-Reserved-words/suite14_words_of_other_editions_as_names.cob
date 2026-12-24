      *>--- conformance-case
      *> id: suite14_words_of_other_editions_as_names
      *> rules: [2014-SR-8.9-T1, 2014-SR-8.9-T2, 2014-SR-8.9-T3]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:8.9 lists the reserved words of the edition. The words
      *> below are those that the list of §2002:8.9 or of §2023:8.9 has
      *> and the list of §2014:8.9 has not. None is reserved here, so
      *> each is a user-defined word (§2014:8.3.1.1). Word n receives
      *> n, and the group then holds the numbers in order. A compiler
      *> that takes its list from the edition before or after refuses
      *> the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WC563D2B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ALL-WORDS.
           05  B-SHIFT-L PIC X(3).
           05  B-SHIFT-LC PIC X(3).
           05  B-SHIFT-R PIC X(3).
           05  B-SHIFT-RC PIC X(3).
           05  CD PIC X(3).
           05  COMMIT PIC X(3).
           05  COMMUNICATION PIC X(3).
           05  DEBUGGING PIC X(3).
           05  DISABLE PIC X(3).
           05  EDITING PIC X(3).
           05  EGI PIC X(3).
           05  EMI PIC X(3).
           05  ENABLE PIC X(3).
           05  END-RECEIVE PIC X(3).
           05  END-SEND PIC X(3).
           05  ESI PIC X(3).
           05  EXCLUSIVE-OR PIC X(3).
           05  FINALLY PIC X(3).
           05  LOCATION PIC X(3).
           05  MESSAGE PIC X(3).
           05  MESSAGE-TAG PIC X(3).
           05  PADDING PIC X(3).
           05  PURGE PIC X(3).
           05  QUEUE PIC X(3).
           05  RECEIVE PIC X(3).
           05  ROLLBACK PIC X(3).
           05  SEGMENT PIC X(3).
           05  SEND PIC X(3).
           05  SUB-QUEUE-1 PIC X(3).
           05  SUB-QUEUE-2 PIC X(3).
           05  SUB-QUEUE-3 PIC X(3).
           05  TERMINAL PIC X(3).
           05  TEXT PIC X(3).
           05  XOR PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO ALL-WORDS
           MOVE "01" TO B-SHIFT-L
           MOVE "02" TO B-SHIFT-LC
           MOVE "03" TO B-SHIFT-R
           MOVE "04" TO B-SHIFT-RC
           MOVE "05" TO CD
           MOVE "06" TO COMMIT
           MOVE "07" TO COMMUNICATION
           MOVE "08" TO DEBUGGING
           MOVE "09" TO DISABLE
           MOVE "10" TO EDITING
           MOVE "11" TO EGI
           MOVE "12" TO EMI
           MOVE "13" TO ENABLE
           MOVE "14" TO END-RECEIVE
           MOVE "15" TO END-SEND
           MOVE "16" TO ESI
           MOVE "17" TO EXCLUSIVE-OR
           MOVE "18" TO FINALLY
           MOVE "19" TO LOCATION
           MOVE "20" TO MESSAGE
           MOVE "21" TO MESSAGE-TAG
           MOVE "22" TO PADDING
           MOVE "23" TO PURGE
           MOVE "24" TO QUEUE
           MOVE "25" TO RECEIVE
           MOVE "26" TO ROLLBACK
           MOVE "27" TO SEGMENT
           MOVE "28" TO SEND
           MOVE "29" TO SUB-QUEUE-1
           MOVE "30" TO SUB-QUEUE-2
           MOVE "31" TO SUB-QUEUE-3
           MOVE "32" TO TERMINAL
           MOVE "33" TO TEXT
           MOVE "34" TO XOR
           DISPLAY ALL-WORDS (1:42)
           DISPLAY ALL-WORDS (43:42)
           DISPLAY ALL-WORDS (85:18)
           STOP RUN.
