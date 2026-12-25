      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_4-1
      *> rules: [2002-GR-8.5.1.5.4-1, 2014-GR-8.5.1.5.4-1,
      *>    GR-8.5.1.6.4-1, 2002-GR-8.5.1.5.3-p1,
      *>    2014-GR-8.5.1.5.3-p1, GR-8.5.1.6.3-p1, GR-13.16.4-1,
      *>    2014-GR-13.16.3-1, 2002-GR-13.14.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.5.4 GR1: synchronization is accomplished "By
      *> use of the SYNCHRONIZED clause". Without the clause a bit
      *> item that follows a bit item is "at the next bit position
      *> in storage" (§2002:8.5.1.5.3 p1), so the three bit items
      *> of H share one byte. With it, "no other data item occupies
      *> any of the byte positions between the leftmost and
      *> rightmost natural boundaries delimiting this data item"
      *> (§2002:13.16.53.3 GR1), so the middle item of G shares no
      *> byte with its neighbours and G has three bytes at least,
      *> wherever the implementor puts the boundaries: a wider one
      *> only lengthens G. Fails if the clause does not align the
      *> item. The later texts have the same rule: §2014:8.5.1.5.4
      *> GR1, §2023:8.5.1.6.4 GR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCBIT3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G-A PIC 1 USAGE BIT.
           05  G-B PIC 1 USAGE BIT SYNCHRONIZED.
           05  G-C PIC 1 USAGE BIT.
       01  H.
           05  H-A PIC 1 USAGE BIT.
           05  H-B PIC 1 USAGE BIT.
           05  H-C PIC 1 USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION LENGTH (H) = 1
               DISPLAY "PLAIN BITS SHARE ONE BYTE"
           ELSE
               DISPLAY "WRONG: PLAIN BITS SHARE ONE BYTE"
           END-IF
           IF FUNCTION LENGTH (G) >= 3
               DISPLAY "SYNC BIT HAS ITS OWN BYTE"
           ELSE
               DISPLAY "WRONG: SYNC BIT HAS ITS OWN BYTE"
           END-IF
           STOP RUN.
