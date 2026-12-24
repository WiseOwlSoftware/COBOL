      *>--- conformance-case
      *> id: pb8183_inspect_operand_content
      *> rules: [GR-14.9.22.4-4, 2014-GR-14.9.21.3-4, 2002-GR-14.8.21.3-3,
      *>    GR-14.6.13.2-1, GR-14.6.13.2-2, 2014-GR-14.6.12.2-1,
      *>    2014-GR-14.6.12.2-2, 2002-GR-14.5.12.2-1, 2002-GR-14.5.12.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Which operands of INSPECT have their content checked
      *> (EC-DATA-INCOMPATIBLE, 2023:14.6.13.2, 2014:14.6.12.2,
      *> 2002:14.5.12.2: a boolean or numeric SENDING item).
      *> 2023:14.9.22.4 GR4 (2014:14.9.21.3 GR4, 2002:14.8.21.3 GR3):
      *>   b) an unsigned numeric item "is inspected as though it had been
      *>      redefined as alphanumeric": the item read is the
      *>      redefinition, so nothing is checked;
      *>   d) a signed numeric item is inspected "as though it had been
      *>      moved to an unsigned numeric data item": that move
      *>      references its content;
      *>   a) a boolean item is a character-string of its category.
      *> Identifier-1 is a sending operand in FORMAT 1 alone (SR8); a
      *> TALLYING REPLACING statement executes a FORMAT 1 first (GR19).
      *> In a REPLACING or CONVERTING statement it is a receiving operand,
      *> whose content is not referenced.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8183C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEEN PIC X(10).
       01 U-AREA PIC X(4).
       01 U-GROUP REDEFINES U-AREA.
          05 U PIC 9(4).
       01 S-AREA PIC X(4).
       01 S-GROUP REDEFINES S-AREA.
          05 S PIC S9(3) SIGN TRAILING SEPARATE.
       01 B-AREA PIC X(3).
       01 B-GROUP REDEFINES B-AREA.
          05 B PIC 1(3) USAGE DISPLAY.
       01 X PIC X(4).
       01 BX PIC 1(3) USAGE DISPLAY.
       01 K PIC 9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       CHECK-SECTION SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       CHECK-PARAGRAPH.
           MOVE "RAISED" TO SEEN.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARAGRAPH.
           PERFORM SET-UP.
           INSPECT U TALLYING K FOR ALL "1".
           DISPLAY "TALLYING UNSIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT S TALLYING K FOR ALL "1".
           DISPLAY "TALLYING SIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT B TALLYING K FOR ALL B"1".
           DISPLAY "TALLYING BOOLEAN " SEEN.
           PERFORM SET-UP.
           INSPECT U REPLACING LEADING SPACE BY "0".
           DISPLAY "REPLACING UNSIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT S REPLACING ALL "A" BY "0".
           DISPLAY "REPLACING SIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT B REPLACING ALL B"1" BY B"0".
           DISPLAY "REPLACING BOOLEAN " SEEN.
           PERFORM SET-UP.
           INSPECT U TALLYING K FOR ALL "1"
               REPLACING LEADING SPACE BY "0".
           DISPLAY "TALLYING REPLACING UNSIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT S TALLYING K FOR ALL "1"
               REPLACING ALL "A" BY "0".
           DISPLAY "TALLYING REPLACING SIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT B TALLYING K FOR ALL B"1"
               REPLACING ALL B"1" BY B"0".
           DISPLAY "TALLYING REPLACING BOOLEAN " SEEN.
           PERFORM SET-UP.
           INSPECT U CONVERTING " " TO "0".
           DISPLAY "CONVERTING UNSIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT S CONVERTING "A" TO "0".
           DISPLAY "CONVERTING SIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT B CONVERTING B"1" TO B"0".
           DISPLAY "CONVERTING BOOLEAN " SEEN.
           PERFORM SET-UP.
           INSPECT X TALLYING K FOR ALL U.
           DISPLAY "TALLIED UNSIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT X TALLYING K FOR ALL S.
           DISPLAY "TALLIED SIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT BX TALLYING K FOR ALL B.
           DISPLAY "TALLIED BOOLEAN " SEEN.
           PERFORM SET-UP.
           INSPECT X TALLYING K FOR CHARACTERS
               BEFORE INITIAL U.
           DISPLAY "DELIMITER UNSIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT X TALLYING K FOR CHARACTERS
               BEFORE INITIAL S.
           DISPLAY "DELIMITER SIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT BX TALLYING K FOR CHARACTERS
               BEFORE INITIAL B.
           DISPLAY "DELIMITER BOOLEAN " SEEN.
           PERFORM SET-UP.
           INSPECT X REPLACING ALL U BY "WXYZ".
           DISPLAY "REPLACED UNSIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT X REPLACING ALL S BY "XYZ".
           DISPLAY "REPLACED SIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT BX REPLACING ALL B BY B"111".
           DISPLAY "REPLACED BOOLEAN " SEEN.
           PERFORM SET-UP.
           INSPECT X REPLACING ALL "5678" BY U.
           DISPLAY "REPLACEMENT UNSIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT X REPLACING ALL "567" BY S.
           DISPLAY "REPLACEMENT SIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT BX REPLACING ALL B"110" BY B.
           DISPLAY "REPLACEMENT BOOLEAN " SEEN.
           PERFORM SET-UP.
           INSPECT X CONVERTING U TO "WXYZ".
           DISPLAY "FROM-SET UNSIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT X CONVERTING S TO "XYZ".
           DISPLAY "FROM-SET SIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT BX CONVERTING B TO B"111".
           DISPLAY "FROM-SET BOOLEAN " SEEN.
           PERFORM SET-UP.
           INSPECT X CONVERTING "5678" TO U.
           DISPLAY "TO-SET UNSIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT X CONVERTING "567" TO S.
           DISPLAY "TO-SET SIGNED " SEEN.
           PERFORM SET-UP.
           INSPECT BX CONVERTING B"110" TO B.
           DISPLAY "TO-SET BOOLEAN " SEEN.
           STOP RUN.
       SET-UP.
           MOVE "NOT RAISED" TO SEEN.
           MOVE "  12" TO U-AREA.
           MOVE "A12+" TO S-AREA.
           MOVE "1X0" TO B-AREA.
           MOVE "5678" TO X.
           MOVE B"110" TO BX.
           MOVE 0 TO K.
