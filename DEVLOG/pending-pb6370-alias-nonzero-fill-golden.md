## PB6370: a non-zero-fill golden for the OPTIONS INITIALIZE alias INDEX, FLOAT and COMP arms

The PB6259 alias golden filled with X"00", which equals the no-OPTIONS default, so it proved only that the program
compiles. Re-probe on this build: with fill X"01" the compiler is right for every arm. New case
`pb6370_options_initialize_alias_nonzero_fill` (14.6.2.3.2 GRL2.1, 11.9.10.4 GR5): the INDEX pair is read through
both names and a PIC X(8) image that must hold eight 0x01 bytes (an index data item compares only with an index item,
so no literal compare is legal); the FLOAT-LONG pair is positive and below 1.0E-300 (the binary64 pattern
0x0101010101010101 is about 7.7486E-304); the 9(4) and 9(9) COMP pairs read 0257 and 016843009 through both names.
A repeated byte keeps the expected values independent of byte order. Refused-below-2023 arm: already held by
pb152-options-initialize-below-2023, so none added. Targeted test: Conformance.trx, SuiteTest ... pb6370 outcome Passed
(1 passed, 0 failed); generate.py --check GREEN.
