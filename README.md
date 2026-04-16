# single_scripts

A collection of individual scripts to help with various tasks. Each script is self-contained and solves one specific problem — no frameworks, no dependencies beyond what's noted in the file itself.

## Scripts

| Script | Description |
|---|---|
| `resize-images.sh` | Shrinks any image in the current directory to under 1 MB in-place, using smart percentage scaling with retry logic. Requires ImageMagick. |

## Usage

Each script is standalone. Download the one you need, make it executable, and run it:

```bash
chmod +x script-name.sh
./script-name.sh
```

Any dependencies or requirements are documented in the script's header comment.

## License

MIT — see [LICENSE](LICENSE)
