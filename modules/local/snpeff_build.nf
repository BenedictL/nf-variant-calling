process SNPEFF_BUILD {
    tag "${gtf.name}"
    label 'process_low'
    container 'quay.io/biocontainers/snpeff:5.2--hdfd78af_1'

    input:
    path fasta
    path gtf

    output:
    path "snpeff_db", emit: db

    script:
    """
    mkdir -p snpeff_db/data/genome
    cp ${fasta} snpeff_db/data/genome/sequences.fa
    cp ${gtf} snpeff_db/data/genome/genes.gtf
    echo "genome.genome : genome" > snpeff_db/snpEff.config

    snpEff -Xmx${(task.memory.toMega() * 0.8) as int}m build -gtf22 -noCheckCds -noCheckProtein \\
        -config snpeff_db/snpEff.config -dataDir "\$PWD/snpeff_db/data" genome
    """

    stub:
    """
    mkdir -p snpeff_db/data
    touch snpeff_db/snpEff.config
    """
}
