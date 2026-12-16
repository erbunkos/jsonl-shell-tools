# jsonl-shell-tools

Two small bash wrappers for reading JSONL files when a full runtime is overkill.
Both commands stream records, so they slot into a pipe without buffering the file.

## Quick start

```sh
bin/jsonl-count --field level logs/app.jsonl
bin/jsonl-head -n 3 logs/app.jsonl
```

Given `logs/app.jsonl`:

```json
{"id":1,"level":"info"}
{"id":2,"level":"warn"}
{"id":3,"level":"info"}
```

The two commands above print:

```
3	2
{"id":1,"level":"info"}
{"id":2,"level":"warn"}
{"id":3,"level":"info"}
```

## jsonl-count

| flag | meaning |
| --- | --- |
| `-f, --field NAME` | also report the number of distinct values for NAME |
| `-b, --blank` | count blank lines as records |
| `-h, --help` | print usage and exit |

Output is a single line: the record total, then a tab and the distinct count when `--field` is set.

## jsonl-head

| flag | meaning |
| --- | --- |
| `-n, --lines N` | records to print, default from `default_lines` in the config |
| `-f, --field NAME` | only print records that carry NAME |
| `-h, --help` | print usage and exit |

## Configuration

`config/jsonl-tools.yml` holds flat `key: value` pairs and is read once at startup.
Set `JSONL_TOOLS_CONFIG` to point the tools at a different file.

```yaml
default_lines: 5
skip_blank: true
field_separator: "\t"
```

## Exit codes

| code | meaning |
| --- | --- |
| 0 | success |
| 2 | bad usage, unreadable file, or a non-numeric record count |

## Tests

```sh
tests/run-tests.sh
```
