#!/usr/bin/env bash
# Detect fusion genes in paired-end RNA-seq samples with STAR and Arriba (hg19).
#
# Usage:
#   STAR_INDEX=... REF_GENOME=... GENE_ANNOTATION=... BLACKLIST=... \
#     bash scripts/run_pipeline.sh [SRR accession ...]
#
# With no accessions, the three project samples are processed.
# Optional: OUTPUT_DIR (default: output), THREADS (default: 8)
set -euo pipefail

: "${STAR_INDEX:?Set STAR_INDEX to the STAR genome index directory}"
: "${REF_GENOME:?Set REF_GENOME to the hg19 FASTA file}"
: "${GENE_ANNOTATION:?Set GENE_ANNOTATION to the GTF file}"
: "${BLACKLIST:?Set BLACKLIST to the Arriba hg19 blacklist}"
OUTPUT_DIR="${OUTPUT_DIR:-output}"
THREADS="${THREADS:-8}"

SAMPLES=("$@")
if [ ${#SAMPLES[@]} -eq 0 ]; then
    SAMPLES=(SRR25814460 SRR25814471 SRR25814475)
fi

for tool in fasterq-dump STAR samtools arriba; do
    command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }
done

for SAMPLE in "${SAMPLES[@]}"; do
    DIR="$OUTPUT_DIR/$SAMPLE"
    mkdir -p "$DIR"
    echo "== $SAMPLE"

    # 1. Download paired reads as FASTQ
    if [ ! -s "$DIR/${SAMPLE}_2.fastq" ]; then
        fasterq-dump "$SAMPLE" --split-files --threads "$THREADS" --outdir "$DIR"
    fi

    # 2. Align with STAR, keeping chimeric reads (Arriba's recommended settings)
    STAR --runThreadN "$THREADS" \
        --genomeDir "$STAR_INDEX" --genomeLoad NoSharedMemory \
        --readFilesIn "$DIR/${SAMPLE}_1.fastq" "$DIR/${SAMPLE}_2.fastq" \
        --outFileNamePrefix "$DIR/" \
        --outSAMtype BAM Unsorted --outSAMunmapped Within \
        --outFilterMultimapNmax 50 --peOverlapNbasesMin 10 \
        --alignSplicedMateMapLminOverLmate 0.5 \
        --alignSJstitchMismatchNmax 5 -1 5 5 \
        --chimSegmentMin 10 --chimOutType WithinBAM HardClip \
        --chimJunctionOverhangMin 10 --chimScoreDropMax 30 \
        --chimScoreJunctionNonGTAG 0 --chimScoreSeparation 1 \
        --chimSegmentReadGapMax 3 --chimMultimapNmax 50

    # 3. Call fusions
    arriba -x "$DIR/Aligned.out.bam" \
        -g "$GENE_ANNOTATION" -a "$REF_GENOME" -b "$BLACKLIST" \
        -o "$DIR/fusions.tsv" -O "$DIR/fusions.discarded.tsv"

    # 4. Sort and index the alignments for IGV or Arriba's draw_fusions.R
    samtools sort -@ "$THREADS" -o "$DIR/Aligned.sorted.bam" "$DIR/Aligned.out.bam"
    samtools index "$DIR/Aligned.sorted.bam"
    rm -f "$DIR/Aligned.out.bam"
done

echo "Done. Fusion calls: $OUTPUT_DIR/<sample>/fusions.tsv"
