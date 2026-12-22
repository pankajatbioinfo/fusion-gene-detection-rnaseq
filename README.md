# Fusion Gene Detection from RNA-seq

Finding fusion genes formed by structural variation during cancer development, using RNA-seq libraries from GEO dataset [GSE241942](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE241942).

FOMB course project, Group 06.

## Questions

1. Which fusion genes can be found in the selected RNA-seq libraries?
2. Why are certain fusions or translocations more enriched in a cancer type?
3. Are fusion genes drivers, or do they get selected?

## Samples

| SRA run | Source |
|---|---|
| SRR25814460 | GSE241942 |
| SRR25814471 | GSE241942 |
| SRR25814475 | GSE241942 |

## Pipeline

1. Download paired reads (`fasterq-dump`)
2. Align to hg19 (`STAR`)
3. Call fusions (`arriba`)
4. Sort and index alignments (`samtools`)

## Usage

```bash
conda env create -f environment.yml
conda activate fusion-genes
```

You need the hg19 genome (FASTA), a matching gene annotation (GTF), a STAR index built from both, and Arriba's hg19 blacklist. The [Arriba documentation](https://arriba.readthedocs.io/en/latest/) covers getting these files. Then run:

```bash
export STAR_INDEX=/path/to/STAR_index_hg19
export REF_GENOME=/path/to/hg19.fa
export GENE_ANNOTATION=/path/to/hg19.gtf
export BLACKLIST=/path/to/blacklist_hg19.tsv.gz

bash scripts/run_pipeline.sh
```

Each sample gets its own folder under `output/`, with accepted calls in `fusions.tsv` and filtered-out calls in `fusions.discarded.tsv`.

## Results

- 70 fusion events in total; translocations and deletions/read-throughs were the most common types.
- Frequently involved genes include TM4SF18, HIST1H3D, ZNF91 and FAM175A.
- Recurring breakpoint regions include chr3:149051370, chrX and chr11.
- Many events involve intergenic regions or UTRs.

[`results/fusions_excerpt.tsv`](results/fusions_excerpt.tsv) holds the 17 events shown in the presentation.

## Repository layout

```
scripts/run_pipeline.sh              Pipeline script (STAR + Arriba)
scripts/original_project_script.sh   Original project script (Bowtie2 + Arriba), kept for reference
results/fusions_excerpt.tsv          Fusion events shown in the presentation
docs/                                Project presentation
environment.yml                      Conda environment
```

`run_pipeline.sh` is a cleaned-up version of the original script. It uses STAR because Arriba reads the chimeric alignments that STAR produces. The results above come from the original project work and have not been regenerated with it.

## Team

- Vishma Pratim Das
- Pankaj Kumar
- Heeram Hashmi
- Mayuri Dhakane
