// Weak calls are kept in the VCF but marked LowQual in the FILTER column.
process BCFTOOLS_CALL {
    tag "${meta.id}"
    label 'process_low'
    container 'quay.io/biocontainers/bcftools:1.20--h8b25389_0'

    publishDir "${params.outdir}/variants", mode: 'copy'

    input:
    tuple val(meta), path(bam), path(bai)
    path fasta

    output:
    tuple val(meta), path("*.vcf.gz"), path("*.vcf.gz.tbi"), emit: vcf
    tuple val(meta), path("*.bcftools_stats.txt")          , emit: stats

    script:
    """
    set -o pipefail
    bcftools mpileup --max-depth ${params.max_depth} -f ${fasta} -a FORMAT/AD,FORMAT/DP -Ou ${bam} \\
        | bcftools call --multiallelic-caller --variants-only --ploidy ${params.ploidy} -Ou \\
        | bcftools filter --soft-filter LowQual --exclude 'QUAL<${params.min_qual} || FORMAT/DP<${params.min_depth}' -Oz -o ${meta.id}.vcf.gz
    bcftools index --tbi ${meta.id}.vcf.gz
    bcftools stats --apply-filters PASS ${meta.id}.vcf.gz > ${meta.id}.bcftools_stats.txt
    """

    stub:
    """
    touch ${meta.id}.vcf.gz ${meta.id}.vcf.gz.tbi ${meta.id}.bcftools_stats.txt
    """
}
