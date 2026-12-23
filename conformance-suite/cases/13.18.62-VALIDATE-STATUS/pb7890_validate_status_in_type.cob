      *>--- conformance-case
      *> id: pb7890_validate_status_in_type
      *> rules: [GR-13.18.62.4-1, SR-13.18.62.3-4,
      *>    2002-SR-13.16.60.2-3, GR-13.18.57.4-1,
      *>    2002-GR-13.16.55.3-1, 2014-GR-13.18.57.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7890.
      *> A VALIDATE-STATUS clause in a type declaration that names an
      *> item of the same declaration. The declaration has no storage
      *> (§2023:13.18.58.4 GR2), so no message is stored in it; each
      *> entry of the type has the clause (§2023:13.18.57.4 GR1), and
      *> VN in it names the VN of the same entry (§2023:8.4.2.2.1 SR5).
      *> DERIVATION: R1's VN is "XY", invalid on format, so S OF R1 is
      *> "E". R2's is "12", valid, no clause takes effect, and S OF R2
      *> is initialized. CT is an entry of a type whose two status
      *> subjects name an item outside the type, OUTN, which is valid:
      *> NO ERROR stores "K", ERROR stores nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7890D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 V.
             10 VN PIC 9(2).
          05 S PIC X VALIDATE-STATUS "E" WHEN ERROR FOR VN.
       01 R1 TYPE T.
       01 R2 TYPE T.
       01 OUTR.
          05 OUTN PIC 9(2) VALUE 5.
       01 CTT TYPEDEF.
          05 CA PIC X VALIDATE-STATUS "E" WHEN ERROR FOR OUTN.
          05 CB PIC X VALIDATE-STATUS "K" WHEN NO ERROR FOR OUTN.
       01 CT TYPE CTT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "XY" TO V OF R1
           MOVE "12" TO V OF R2
           VALIDATE V OF R1 V OF R2
           DISPLAY "[" S OF R1 "][" S OF R2 "]"
           VALIDATE OUTR
           DISPLAY "[" CT "]"
           STOP RUN.
