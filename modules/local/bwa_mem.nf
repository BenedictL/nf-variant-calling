// Align trimmed reads and sort in one step, so no huge SAM file is written to disk.
process BWA_MEM {
    tag "${meta.id}"
    label 'process_low'
    container 'quay.io/biocontainers/mulled-v2-fe8faa35dbf6dc65a0f7f5d4ea12e31a79f73e40:219b6c272b25e7e642ae3ff0bf0c5c81a5135ab4-0'

    input:
    tuple val(meta), path(reads)
    path index

    output:
    tuple val(meta), path("*.sorted.bam"), emit: bam

    script:
    // "\\t" in Groovy becomes a literal \t, which bwa turns into a tab.
    def read_group = "@RG\\tID:${meta.id}\\tSM:${meta.id}\\tPL:ILLUMINA"
    """
    set -o pipefail
    bwa mem -t ${task.cpus} -R '${read_group}' ${index}/genome ${reads} \\
        | samtools sort -@ ${task.cpus} -o ${meta.id}.sorted.bam -
    """

    stub:
    """
    touch ${meta.id}.sorted.bam
    """
}
