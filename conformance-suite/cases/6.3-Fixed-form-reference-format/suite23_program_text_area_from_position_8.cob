      *>--- conformance-case
      *> id: suite23_program_text_area_from_position_8
      *> rules: [SR-6.3.1-p8, SR-6.3.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:6.3.1: "The program-text area begins in character
      *> position 8". Each line of the program begins there, in the
      *> first position of the area. Where the area ends is the
      *> implementor's choice, so no line comes near its end.
      *> §2023:6.3.2: the content of the sequence number area "may
      *> consist of any character in the computer's coded character
      *> set. There is no requirement that the content of the sequence
      *> number area appear in any particular sequence or be unique."
      *> The labels below repeat, descend, and hold a quotation mark, a
      *> comment indicator, a COPY and a hyphen; none of them is
      *> program text.
      *> Fails if the area begins in another position (the first letter
      *> of each line is lost or the line is refused), or if a label is
      *> read or checked.
000300 IDENTIFICATION DIVISION.
000300 PROGRAM-ID. S23PTA.
"DISPL DATA DIVISION.
*>ZZZZ WORKING-STORAGE SECTION.
000100 01 W-A PIC X(4) VALUE "AREA".
COPY X PROCEDURE DIVISION.
-/*-/* MAIN-P.
999999 DISPLAY "FROM 8 " W-A
.....  MOVE "MORE" TO W-A
000001 DISPLAY W-A
000001 STOP RUN.
