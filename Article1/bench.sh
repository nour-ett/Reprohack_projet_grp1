# exemple d'un run effectué lors du benchmark
rm -r work/
rm -r .nextflow*
nextflow run main.nf --benchmark_id 1 --a AGATCGGAAGAGC
rm -r work/
rm -r .nextflow*