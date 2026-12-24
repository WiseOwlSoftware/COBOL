*>--- conformance-case
*> id: pb9154_description_of_an_unchecked_element
*> rules: [GR-14.8.4.1-p1, GR-14.8.4.3-p1, GR-13.18.22.4-6]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> "Within a run unit, if two or more source elements describe the same external data record, ... the records
*> shall define the same number of bytes" (§2023:13.18.22.4 GR6). The conflict is checked where the activating
*> and the activated element enable it (§2023:14.8.4.1). The main program and PB9154D enable it; PB9154B, which
*> described the record first with 10 bytes, enables nothing, and its description counts all the same. The main
*> program describes no record. (kb/Work PB9154)
*>
*> EXPECTED VALUES: PB9154B runs twice, unchecked; PB9154G (10 bytes) is called; PB9154D (5 bytes) is not.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9154A.
PROCEDURE DIVISION.
M.
>>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
    CALL "PB9154B".
    CALL "PB9154B".
    CALL "PB9154G"
        ON EXCEPTION DISPLAY "G NOT CALLED"
        NOT ON EXCEPTION DISPLAY "G CALLED"
    END-CALL.
    CALL "PB9154D"
        ON EXCEPTION DISPLAY "D NOT CALLED"
        NOT ON EXCEPTION DISPLAY "D CALLED"
    END-CALL.
    STOP RUN.
>>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING OFF
END PROGRAM PB9154A.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9154B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PB9154-R PIC X(10) EXTERNAL.
PROCEDURE DIVISION.
M.
    MOVE "ABCDEFGHIJ" TO PB9154-R.
    DISPLAY "B " PB9154-R.
    GOBACK.
END PROGRAM PB9154B.
>>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9154D.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PB9154-R PIC X(5) EXTERNAL.
PROCEDURE DIVISION.
M.
    DISPLAY "D " PB9154-R.
    GOBACK.
END PROGRAM PB9154D.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9154G.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PB9154-R PIC X(10) EXTERNAL.
PROCEDURE DIVISION.
M.
    DISPLAY "G " PB9154-R.
    GOBACK.
END PROGRAM PB9154G.
