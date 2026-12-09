## Entry 4460 — 2026-12-06 16:49 PST — DOC-A.1-5 defines an ACCEPT transfer as one line; PB6851 files four 85 refusals that cite 2023

The 1985 code re-reads of account 1's PB6849 (Carrier fact) left two rows CONFORMS but DOUBTFUL under the refuter.

**1985-GR-VI.6.5.4-4 (ACCEPT GR4).** DOC-A.1-5 said a transfer is "one 80-character card-image record" and, in the same
cell, that the records of a line the receiver did not take are ignored. Under the first sentence a 105-character line
is two transfers, so ignoring its second record drops data never transferred, which GR4b does not allow
(§1985:VI.6.5.4 GR4b ignores only "The remaining characters of the transferred data which do not fit into the receiving
data item"). The behaviour is right and the definition was wrong: GR2 lets the implementor define the size of a data
transfer for each device, and the device's transfer is one line of standard input, its size a whole number of
80-character records. Under that definition `AcceptSource.Device` is GR3, GR4a and GR4b word for word, and "every ACCEPT
begins at a new line" follows from GR4b instead of being a separate choice. DOC-A.1-5 and the comments of
`AcceptSource.Device` now say so; no behaviour changed, and the register extract is regenerated.

**1985-GR-VI.6.8.4-1 (COMPUTE GR1).** The store conforms, but `COMPUTE A = "5"` at `--std 85` is refused as a 2023
Format 2 boolean COMPUTE citing §2023:8.8.2 and §2023:14.9.8.3 SR2, a construct 1985 does not have. The same re-reads (and
PB6839's) found three more 85 refusals in 2023's words: COBOL1651 says "SR8 requires" while citing §1985:VI.6.25.3 SR6,
COBOL1632 cites §2023 INSPECT rules and prints 'FUNCTIONWHEN-COMPILED', COBOL2306 cites §2023:14.9.43.3 SR1 for a
national literal 1985 does not have. All four reproduce on origin/main; filed as kb/Work PB6851 (misleads diagnosis,
1985).

