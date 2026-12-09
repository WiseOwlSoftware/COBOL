"""Two real 2002 block records, copied unchanged from the PB5456 campaign's records (E:/COBOL-coord/scratch/pb5456/out)
and the 2002 manifest's `blocks` at the time of copy: the block-disposition writer's proof on real records
(test_import_dispositions.case_09, kb/Work PB5456). Not an import: the campaign's records are imported by the mint.
`measured` is the content-keyed scan's reading of the clause (extract_rule_catalog.manifest_units(2002)), its `digest`
the block key."""

#: 02u-10's not-rules §2002:8.5.1.2.1 with its UPHELD refuter record, and 02u-01's rules §2002:6 with its items map.
BLOCKS_2002 = [{'slice': '02u-10',
  'clause': '8.5.1.2.1',
  'declared': {'title': 'Level-numbers',
               'ordinals': 3,
               'lists': 1,
               'longest': 3,
               'disposition': 'pending',
               'why': 'no 2023 clause of the manifest carries the same text: adjudicate by §2002:5.2.1 (a syntax '
                      'rule) and §2002:5.2.2 (a general rule)',
               'candidate': {'clause': '§2023:8.5.1.3.2', 'similarity': 0.991, 'disposition': 'rules', 'kind': 'GR'}},
  'reader': {'clause': '8.5.1.2.1',
             'disposition': 'not-rules',
             'shape': 'single-list',
             'ordinals': 3,
             'citation': '§2002:8.5.1.2.1',
             'quoted': 'Entries that specify condition-names',
             'reason': 'Enumerates the three entry types with no true concept of level: RENAMES entries, '
                       'noncontiguous working-storage, local-storage and linkage items, condition-names. '
                       "GR-13.16.31.3-2 states the same: 'Special level-numbers have been assigned to certain "
                       "entries where there is no real concept of hierarchy', its a) to c) the 77 noncontiguous "
                       'items, 66 RENAMES entries and 88 condition-names. Nothing normative of its own; p4 to p6 '
                       'restate the same rule.',
             'candidate_2023': '§2023:8.5.1.3.2 block rules GR (similarity 0.991); departed from: in 2002 '
                               'GR-13.16.31.3-2 already states the three entry types, so rows here would duplicate '
                               'it'},
  'refuters': [{'unit': '8.5.1.2.1',
                'digest': '21e7630af32c',
                'clause': '8.5.1.2.1',
                'disposition': 'not-rules',
                'outcome': 'UPHELD',
                'attempt': 'Find what the three-item list requires or permits that no rule states: RENAMES, '
                           'noncontiguous, condition-name entries having no level concept.',
                'reason': "GR-13.16.31.3-2 states the same: 'Special level-numbers have been assigned to certain "
                          "entries where there is no real concept of hierarchy', a) 77 noncontiguous items, b) 66 "
                          'RENAMES, c) 88 condition-names (c is wider than item 3, so nothing is lost). The list '
                          "enumerates kinds that rule defines. Digest is the clause body's (heading and page marker "
                          'excluded; the 2002 manifest keeps none).',
                'citation': '§2002:13.16.31.3 GR2',
                'quoted': 'Special level-numbers have been assigned to certain entries',
                'refuter': 'cobol-refuter pb5456 02u-10',
                'date': '2026-12-05',
                'source': 'E:/COBOL-coord/scratch/pb5456/out/02u-10.json'}],
  'measured': {'title': 'Level-numbers', 'ordinals': 3, 'lists': 1, 'longest': 3, 'digest': '21e7630af32c'}},
 {'slice': '02u-01',
  'clause': '6',
  'declared': {'title': 'Reference format',
               'ordinals': 3,
               'lists': 1,
               'longest': 3,
               'disposition': 'pending',
               'why': 'no 2023 clause of the manifest carries the same text: adjudicate by §2002:5.2.1 (a syntax '
                      'rule) and §2002:5.2.2 (a general rule)'},
  'reader': {'clause': '6',
             'disposition': 'rules',
             'kind': {'items': {'1': 'GR', '2': 'GR', '3': 'SR'}},
             'shape': 'single-list',
             'ordinals': 3,
             'citation': '§2002:6',
             'quoted': 'A COBOL compiler shall accept source text and library text written in reference format',
             'reason': "Three numbered rules under 'The following rules apply to the indicated reference formats:', "
                       'each a group of lettered rules for one format. 1 (both forms: positions on a line, a '
                       'compiler shall accept reference format, the implementor specifies the meaning of lines, '
                       'implied separator spaces) and 2 (fixed-form: processed as though converted to free form) '
                       'state meaning: GR. 3 (free-form: 0 to 255 positions on a line, control characters) states '
                       'how a line is written: SR. §2002:5.2.1, 5.2.2.',
             'candidate_2023': "§2023:6.1 block rules {1: GR, 2: GR, 3: SR} (the manifest's, ADMITTED 2026-08-08); "
                               'taken, decided on the 2002 text'},
  'refuters': [],
  'measured': {'title': 'Reference format', 'ordinals': 3, 'lists': 1, 'longest': 3, 'digest': '703155e60965'}}]
