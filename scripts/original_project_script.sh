#Install all prerequisite SAMTOOLS, ARRIBA, BOWTIE2, FATSERQ-DUMB
# Load necessary modules (if applicable, e.g., on a cluster)
module load bowtie2, samtools, arriba

# Define all the necessary paths to the files and the files to be created
REF_GENOME="/path/to/hg19.fa"              # Reference genome (FASTA)
GENE_ANNOTATION="/path/to/hg19.gtf"        # Gene annotation file (GTF)
BLACKLIST="/path/to/blacklist_hg19.txt"     # Arriba blacklist file
OUTPUT_DIR="/path/to/output/"               # Directory to save outputs
BOWTIE_INDEX="/path/to/hg19_index"        # Bowtie index base name

# Create output directory
mkdir -p $OUTPUT_DIR

# Download RNA-seq data in FASTQ format using fasterq-dump
# Replace SRRXXXXXXX with your RNA-seq sample accession IDs (SRR25814460,SRR25814471,SRR25814475)
fasterq-dump SRRXXXXXXX --split-files --outdir $OUTPUT_DIR


# Align reads to the reference genome with the help of bowtie2
pankajkumar@caffeinatedbiol:~/fomb_project$ bowtie2 -p 2 -x $BOWTIE_INDEX \
        -1 $INPUT_DIR/SRR25814460_1.fastq \
        -2 $INPUT_DIR/SRR25814460_2.fastq \
        -S $OUTPUT_DIR/aligned_reads.sam

# Loop through multiple RNA-seq samples to process them
for SAMPLE in SRR25814460 SRR25814471 SRR25814475 ; do
    # Align reads for each sample
    bowtie2 -x $BOWTIE_INDEX \                 # Specify the Bowtie2 index
            -1 $OUTPUT_DIR/${SAMPLE}_1.fastq \ # Path to the first paired-end read file for the sample
            -2 $OUTPUT_DIR/${SAMPLE}_2.fastq \ # Path to the second paired-end read file for the sample
            -S $OUTPUT_DIR/${SAMPLE}_aligned.sam # Output SAM file for the aligned reads
done

# Convert SAM to BAM for easy going of the project
 samtools view -Sb ~/fomb_project/output/aligned_reads.sam > ~/fomb_project/output/aligned_reads.bam

 # Sort and index the BAM file for faster access during downstream analysis
 samtools sort ~/fomb_project/output/aligned_reads.bam -o ~/fomb_project/output/sorted_reads.bam
 samtools index ~/fomb_project/output/sorted_reads.bam

 # Run Arriba to detect fusion genes
arriba -x $OUTPUT_DIR/sorted_reads.bam \
       -g $GENE_ANNOTATION \
       -a $REF_GENOME \
       -b $BLACKLIST \
       -o $OUTPUT_DIR/fusion_predictions.tsv \
       -O $OUTPUT_DIR/fusion_report.pdf


