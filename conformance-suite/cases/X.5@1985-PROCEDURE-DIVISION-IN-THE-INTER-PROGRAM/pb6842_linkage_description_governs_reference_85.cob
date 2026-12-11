      *>--- conformance-case
      *> id: pb6842_linkage_description_governs_reference_85
      *> rules: [1985-GR-X.5.1-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6842, the portable witness of pb873_signed_argument_image_carried_formal. §1985:X.5.1 GR3
      *> (cite.py OK): "At all times in the called program, references to data-name-1 are resolved in accordance with
      *> the description of the item given in the Linkage Section of the called program." The caller's item AMT is
      *> PIC 9(4)V99 holding 12.34, six digit positions with two after the decimal point. The called program describes
      *> the same storage as LK PIC 9(6), an integer: its references see 1234 (the digits of an unsigned display
      *> item are standard data format), and ADD 1 TO LK makes 1235, which the caller reads back through its own
      *> description as 12.35. No sign or computational usage is involved, so the program shows only numeric-edited
      *> items.
      *>   CALLEE=  1234
      *>   CALLER=  12.35
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6842C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT  PIC 9(4)V99 VALUE 12.34.
       01 EC   PIC Z(3)9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB6842D" USING AMT.
           MOVE AMT TO EC
           DISPLAY "CALLER=" EC.
           STOP RUN.
       END PROGRAM PB6842C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6842D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EL   PIC Z(5)9.
       LINKAGE SECTION.
       01 LK   PIC 9(6).
       PROCEDURE DIVISION USING LK.
       SUB-PARA.
           MOVE LK TO EL
           DISPLAY "CALLEE=" EL.
           ADD 1 TO LK.
           EXIT PROGRAM.
       END PROGRAM PB6842D.
