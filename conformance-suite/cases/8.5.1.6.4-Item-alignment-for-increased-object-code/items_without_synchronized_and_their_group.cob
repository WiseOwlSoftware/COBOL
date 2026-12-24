      *>--- conformance-case
      *> id: items_without_synchronized_and_their_group
      *> rules: [GR-8.5.1.6.4-2, GR-8.5.1.6.4-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.6.4: data "need not respect these natural
      *> boundaries", and synchronization is also accomplished "By
      *> recognizing the appropriate natural boundaries and organizing
      *> the data suitably without the use of the SYNCHRONIZED clause."
      *> Items of usage display are aligned at a byte
      *> (§2023:8.5.1.6.1), so no filler stands between them whatever
      *> the word of the computer is: G has 1 + 5 + 2 = 8 characters, B
      *> begins at the seventh, and an implementation may move no item
      *> to a word boundary there. The binary item M of H is organized
      *> as the implementor likes; H has the clause nowhere, and M and
      *> its neighbours hold their values.
      *> Fails if display items are moved to a boundary, so that G is
      *> longer or B begins elsewhere, or if an item of H loses its
      *> value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNOSY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X VALUE "Q".
           05  N PIC 9(5) VALUE 12345.
           05  B PIC XX VALUE "YZ".
       01  GX REDEFINES G PIC X(8).
       01  H.
           05  HA PIC X VALUE "K".
           05  M PIC S9(6) USAGE COMPUTATIONAL VALUE 654321.
           05  HB PIC X VALUE "L".
       01  L PIC Z9.
       01  E PIC -(6)9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY GX
           DISPLAY G (7:2)
           MOVE FUNCTION LENGTH (G) TO L
           DISPLAY L
           ADD 1 TO M
           MOVE M TO E
           DISPLAY HA E HB
           STOP RUN.
