# exemple d'un run effectué lors du benchmark
rm -r work/
rm -r .nextflow*
nextflow run main.nf --benchmark_id 1 --adapter AGATCGGAAGAGC --min_count 10
rm -r work/
rm -r .nextflow*
