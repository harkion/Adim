# Reproducing this audit
From the app source directory:
```sh
swiftc -module-cache-path /tmp/adim-checks/cache Models.swift Audits/ExportVocabulary.swift -o /tmp/adim-checks/export
/tmp/adim-checks/export
python3 Audits/audit_vocabulary.py
```

ExportVocabulary is an independent command-line audit entry point, not app target code.
The Markdown report groups candidates; the CSV retains every lesson/word relationship.
Alias handling is deliberately conservative. These counts are not a finalized number of new flashcards: phrases, inflections, grammar and numbers need editorial judgment.
