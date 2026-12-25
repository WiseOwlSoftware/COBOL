*>--- conformance-case
*> id: arithmetic_is_standard_binary
*> rules: [FMT-11.9.5.1, 2014-FMT-11.9.4.1, GR-14.7.7-3]
*> accept: {from: 2014}
*> requires: [A.3-2]
*> source-format: free
*>---
*> §2023:11.9.5.1 (§2014:11.9.4.1), the general format of the ARITHMETIC clause: the STANDARD-BINARY phrase. The
*> phrase is processor-dependent (§2023:A.3 item 2, §2014:A.3 item 2). 7 / 2 is exact in a standard-binary
*> intermediate data item (§2023:8.8.1.4), so the results are 3.5 and 7.0.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARSTBIN.
OPTIONS.
    ARITHMETIC IS STANDARD-BINARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9V9 VALUE 0.
01 E PIC 9.9.
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE R = 7 / 2
    MOVE R TO E
    DISPLAY E
    ADD R TO R
    MOVE R TO E
    DISPLAY E
    STOP RUN.
END PROGRAM ARSTBIN.
