*>--- conformance-case
*> id: communication_word_as_a_data_name_control
*> rules: [2002-GR-A-p4]
*> accept: [2002]
*> source-format: free
*>---
*> The control of the tests communication_word_..._as_a_data_name: the
*> data-name is no reserved word.
IDENTIFICATION DIVISION.
PROGRAM-ID. COMWRDC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CD-1 PIC X.
PROCEDURE DIVISION.
M-1.
    DISPLAY "MAIN"
    STOP RUN.
