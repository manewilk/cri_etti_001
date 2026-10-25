#!/bin/bash
echo "--- doar > : stdout in fisier, eroarea pe ecran"
ls /etc/hostname /nu_exista > stdout.txt
echo "--- doar 2> : eroarea in fisier, stdout pe ecran"
ls /etc/hostname /nu_exista 2> stderr.txt
echo "--- &> : ambele in fisier, nimic pe ecran"
ls /etc/hostname /nu_exista &> ambele.txt
echo "--- >> adauga la final"
date >> ambele.txt
echo "gata; vezi stdout.txt stderr.txt ambele.txt"
