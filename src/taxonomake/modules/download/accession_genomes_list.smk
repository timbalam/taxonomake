import os.path
from taxonomake.modules.common import (
    config_accession_genomes_list,
    MANIFEST_PATH,
    get_script
)
from taxonomake.modules.scripts.simulate_art import (
    read_genomes_list
)
pathvars:
    type = "accession",
    type_plural = "accessions"

genomes_list = read_genomes_list(config_accession_genomes_list(config))

module common_genomes_list:
    snakefile: "common_genomes_list.smk"

use rule download_genomes from common_genomes_list as download_accession_genomes with:
    input:
        download = [f"<type>_per_otu/{otu}" for otu in genomes_list["otu"]]
    output:
        path = genomes_list["path"].to_list(),
        done = touch("<type>_genomes-download.done")
    params:
        fna = lambda wildcards, input: [
            f"{dir}/ncbi_dataset/data/{otu}/*.fna"
            for dir, otu
            in zip(input.download, genomes_list["otu"])
            ]
    log:
        "logs/<type>_genomes-download.log"

use rule extract_a_genome from common_genomes_list as extract_an_accession_genome

use rule download_a_genome from common_genomes_list as download_an_accession_genome with:
    params:
        download_opts = "genome accession "
