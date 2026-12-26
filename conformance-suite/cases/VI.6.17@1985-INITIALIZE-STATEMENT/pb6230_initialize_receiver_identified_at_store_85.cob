      *>--- conformance-case
      *> id: pb6230_initialize_receiver_identified_at_store_85
      *> rules: [1985-GR-VI.6.17.4-2, 1985-GR-VI.6.17.4-6, 1985-GR-IV.4.3.8.4.4-3,
      *>    2014-GR-14.9.19.3-3, GR-14.9.20.4-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.4 GR2 - INITIALIZE performs all operations as if a
      *> series of MOVE statements had been written, each with an
      *> elementary item as its receiving field, and GR6 sets the items
      *> in the order (left to right) of identifier-1. Each implied MOVE
      *> identifies its receiver immediately before its store
      *> (§1985:VI.6.19.4 GR2), which is the "otherwise specified" of
      *> §1985:IV.4.3.8. So K is set first and the reference modifier of
      *> W(K:1) then uses the new K: line 1 stores Z at W(2:1), line 2
      *> (no REPLACING, K becomes 0 and W spaces) stores spaces at
      *> W(1:2), line 3 stores Q at E(4)(4:1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6230INI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K     PIC 9 VALUE 3.
       01  W     PIC X(6) VALUE "abcdef".
       01  T.
           05  E OCCURS 4 TIMES PIC X(4).
       01  K-E PIC X.
       PROCEDURE DIVISION.
       P0.
           INITIALIZE K W(K:1)
               REPLACING NUMERIC DATA BY 2
                         ALPHANUMERIC DATA BY "Z".
           MOVE K TO K-E
           DISPLAY "I1=" K-E " " W.
           MOVE 3 TO K. MOVE "abcdef" TO W.
           INITIALIZE K W(K + 1:2).
           MOVE K TO K-E
           DISPLAY "I2=" K-E " " W.
           MOVE 2 TO K. MOVE "aaaabbbbccccdddd" TO T.
           INITIALIZE K E(K)(K:1)
               REPLACING NUMERIC DATA BY 4
                         ALPHANUMERIC DATA BY "Q".
           MOVE K TO K-E
           DISPLAY "I3=" K-E " " T.
           STOP RUN.
