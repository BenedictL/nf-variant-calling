process BWA_INDEX {
    tag "${fasta.name}"
    label 'process_low'
    container 'quay.io/biocontainers/bwa:0.7.18--he4a0461_0'

    input:
    path fasta

    output:
    path "bwa", emit: index

    script:
    """
    mkdir bwa
    bwa index -p bwa/genome ${fasta}
    """

    stub:
    """
    mkdir bwa
    touch bwa/genome.{amb,ann,bwt,pac,sa}
    """
}
