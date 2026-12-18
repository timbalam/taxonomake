from taxonomake.modules.common import (
    config_classify_data,
    config_has_accession_genomes_list,
    config_accession_genomes_list,
    config_has_taxon_genomes_list,
    config_has_virus_accession_genomes_list,
    config_virus_accession_genomes_list,
    config_has_classify_data
)
from taxonomake.modules.scripts.simulate_art import (
    read_genomes_list
)

download = []
if config_has_accession_genomes_list(config):
    module accession_genomes_list:
        snakefile: "download/accession_genomes_list.smk"
        config: config

    use rule * from accession_genomes_list

    genomes_list = read_genomes_list(config_accession_genomes_list(config))
    download.append(genomes_list["path"].to_list())
    download.append("accession_genomes-download.done")

if config_has_taxon_genomes_list(config):
    module taxon_genomes_list:
        snakefile: "download/taxon_genomes_list.smk"
        config: config

    use rule * from taxon_genomes_list

    download.append("taxon_genomes-download.done")

if config_has_virus_accession_genomes_list(config):
    module virus_accession_genomes_list:
        snakefile: "download/virus_accession_genomes_list.smk"
        config: config

    use rule * from virus_accession_genomes_list

    genomes_list = read_genomes_list(config_virus_accession_genomes_list(config))
    download.append(genomes_list["path"].to_list())
    download.append("virus_accession_genomes-download.done")

if config_has_classify_data(config):
    module gtdbtk_data:
        snakefile: "download/gtdbtk_data.smk"
        config: config
    
    use rule * from gtdbtk_data

    download.append(config_classify_data(config))

rule all:
    input:
        download
    localrule: True

