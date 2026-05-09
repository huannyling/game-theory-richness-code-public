# Game Theory Richness Code

This repository contains the code portion of the `Github code and data` folder from the local project for the game-theory richness analysis workflow.

## Repository Structure

- `Github code and data/`: original analysis scripts and the original dataset README kept under the source folder name to preserve relative paths used by the scripts
- `docs/`: lightweight documentation for the public repository

## Included Content

- R scripts used in the analysis workflow
- Original `README.txt` distributed with the source data folder

## Excluded Content

The following items were intentionally not uploaded:

- `Github code and data/range_data_raw.nc`
- `Github code and data/level4/`
- `Github code and data/cell_native_region_species_list.csv`
- other large or source-only data files not needed for sharing the code structure publicly

`cell_native_region_species_list.csv` was excluded because it exceeds GitHub's standard 100 MB file limit. The scripts that rely on omitted data files will need those files restored locally in the same relative locations before rerunning the full workflow.

## Notes

- The public repository is code-first rather than a full data mirror.
- File names and the `Github code and data/` directory name were preserved so the original script references remain easy to follow.
- See `docs/excluded-data.md` for details on omitted files and why they were left out.
