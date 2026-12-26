      *>--- conformance-case
      *> id: inspect_replacing_keeps_the_sign
      *> rules: [1985-GR-VI.6.18.4-3, 2002-GR-14.8.21.3-3,
      *>    2014-GR-14.9.21.3-4, GR-14.9.22.4-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.4 GR4 d: "If identifier-1 is a signed numeric
      *> item, the original value of the sign is retained upon
      *> completion of the INSPECT statement." Each item holds -121. The
      *> characters inspected are 1, 2 and 1, so the item becomes -525.
      *> The minus sign shows in the edited item. If the sign were part
      *> of the last character, that 1 would stay. CONVERTING keeps the
      *> sign too: with 1 to 5 and 2 to 3, S3 and S4 become -535; a
      *> compiler that stores the digits alone shows 535.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPSGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC S9(3) VALUE -121.
       01  S2 PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER
              VALUE -121.
       01  S3 PIC S9(3) VALUE -121.
       01  S4 PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER
              VALUE -121.
       01  ED PIC -999.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT S1 REPLACING ALL "1" BY "5".
           MOVE S1 TO ED.
           DISPLAY ED.
           INSPECT S2 REPLACING ALL "1" BY "5".
           MOVE S2 TO ED.
           DISPLAY ED.
           INSPECT S3 CONVERTING "12" TO "53".
           MOVE S3 TO ED.
           DISPLAY ED.
           INSPECT S4 CONVERTING "12" TO "53".
           MOVE S4 TO ED.
           DISPLAY ED.
           STOP RUN.
