      *>--- conformance-case
      *> id: suite23_picture_editing_literal_class
      *> rules: [SR-13.18.40.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR9: the literals of the EDITING phrase are
      *> national where the item is USAGE NATIONAL or its picture has
      *> the symbol N, otherwise alphanumeric, and have no more than
      *> 50 characters.
      *> NN has N in its picture, NU and NF are USAGE NATIONAL; AX, AN
      *> and AF have neither. NN, NU, AX and AN use literal-1, NF and
      *> AF literal-2 and literal-3 (§2023:13.18.40.5 Table 8). LL has
      *> a literal of 50 characters, LN a national one: characters are
      *> counted, not bytes.
      *> Fails if a literal of the required class or of 50 characters
      *> is refused, or is not what is inserted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PELC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN PIC NNTNN EDITING T IS N":".
       01  NU PIC 99T EDITING T IS N"//" USAGE NATIONAL.
       01  NF PIC 999L EDITING L FOR NEGATIVE IS N"-" POSITIVE IS N"+"
              USAGE NATIONAL.
       01  AX PIC XXTXX EDITING T IS "-".
       01  AN PIC 99T EDITING T IS "..".
       01  AF PIC 999L
              EDITING L FOR NEGATIVE IS "neg" POSITIVE IS "pos".
       01  LL PIC 9T EDITING T IS "abcdefghijklmnopqrstuvwxy"
                                 & "ABCDEFGHIJKLMNOPQRSTUVWXY".
       01  LN PIC 9T EDITING T IS N"abcdefghijklmnopqrstuvwxy"
                                & N"ABCDEFGHIJKLMNOPQRSTUVWXY"
              USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"ABCD" TO NN.
           IF NN = N"AB:CD"
               DISPLAY "NATIONAL PICTURE"
           ELSE
               DISPLAY "NATIONAL PICTURE WRONG"
           END-IF.
           MOVE 12 TO NU.
           IF NU = N"12//"
               DISPLAY "NATIONAL USAGE"
           ELSE
               DISPLAY "NATIONAL USAGE WRONG"
           END-IF.
           MOVE -123 TO NF.
           IF NF = N"123-"
               DISPLAY "NATIONAL NEGATIVE"
           ELSE
               DISPLAY "NATIONAL NEGATIVE WRONG"
           END-IF.
           MOVE 123 TO NF.
           IF NF = N"123+"
               DISPLAY "NATIONAL POSITIVE"
           ELSE
               DISPLAY "NATIONAL POSITIVE WRONG"
           END-IF.
           MOVE "ABCD" TO AX.
           DISPLAY "[" AX "]".
           MOVE 12 TO AN.
           DISPLAY "[" AN "]".
           MOVE -123 TO AF.
           DISPLAY "[" AF "]".
           MOVE 123 TO AF.
           DISPLAY "[" AF "]".
           MOVE 1 TO LL.
           DISPLAY "[" LL "]".
           MOVE 1 TO LN.
           IF LN = N"1abcdefghijklmnopqrstuvwxy"
                 & N"ABCDEFGHIJKLMNOPQRSTUVWXY"
               DISPLAY "NATIONAL OF 50"
           ELSE
               DISPLAY "NATIONAL OF 50 WRONG"
           END-IF.
           STOP RUN.
