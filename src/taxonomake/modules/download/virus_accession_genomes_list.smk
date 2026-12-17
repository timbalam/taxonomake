from taxonomake.modules.common import (
    config_virus_accession_genomes_list,
    MANIFEST_PATH,
    get_script
)
from taxonomake.modules.scripts.simulate_art import (
    read_genomes_list
)
pathvars:
    type = "virus_accession",
    type_plural = "virus_accessions"

genomes_list = read_genomes_list(config_virus_accession_genomes_list(config))

rule download_virus_accession_genomes:
    input:
        download = [f"per_otu/{otu}" for otu in genomes_list["otu"]]
    output:
        path = genomes_list["path"].to_list(),
        done = touch("<type>_genomes-download.done")
    log:
        "logs/<type>_genomes-download.log"
    shell:
        "{{ " 
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " 
        "parallel --col-sep '\\t' dirname {{}} ::: {output.path} | "
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " 
        "parallel mkdir -p {{}} '||' true;  " 
        "}} && " 
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " 
        "parallel --col-sep '\\t' cp {{1}}/ncbi_dataset/data/*.fna {{2}} ::: {input.download} :::+ {output.path} &> {log}"

rule extract_a_virus_accession_genome:
    input:
        zip = "ncbi_dataset_{otu}.zip"
    output:
        directory("per_otu/{otu}")
    log:
        "logs/<type>_genomes_{otu}-extract.log"
    shell:
        "rm -r {output[0]}/{{ncbi_dataset,README.md,md5sum.txt}} || true; "
        "unzip {input.zip} -d {output[0]} &> {log}"

rule download_a_virus_accession_genome:
    output:
        "ncbi_dataset_{otu}.zip"
    log:
        "logs/<type>_genomes_{otu}-download.log"
    localrule: True
    params:
        download_opts = "virus genome accession "
    shell:
        f"pixi run --manifest-path {MANIFEST_PATH} -e datasets "
        "datasets download {params.download_opts} --filename {output[0]} {wildcards.otu} &> {log}"
