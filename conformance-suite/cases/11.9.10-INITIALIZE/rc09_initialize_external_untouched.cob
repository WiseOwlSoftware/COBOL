*>--- conformance-case
*> id: rc09_initialize_external_untouched
*> rules: [GR-11.9.10.4-7]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:11.9.10.4 GR7: "External items in the Working-storage section are not
*> initialized when runtime elements are put into the initial state": what E holds
*> survives a first activation of the called program and one after CANCEL, while the
*> internal item I takes the fill each time.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC09EXT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E EXTERNAL PIC X(4).
PROCEDURE DIVISION.
    MOVE "keep" TO E.
    CALL "RC09EXB".
    CANCEL "RC09EXB".
    CALL "RC09EXB".
    STOP RUN.
END PROGRAM RC09EXT.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC09EXB.
OPTIONS.
    INITIALIZE ALL TO X"5A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E EXTERNAL PIC X(4).
01 I PIC X(4).
PROCEDURE DIVISION.
    DISPLAY "E=[" E "]".
    IF I = ALL X"5A" DISPLAY "I FILLED"
    ELSE DISPLAY "I NOT FILLED" END-IF.
    MOVE "used" TO I.
END PROGRAM RC09EXB.
