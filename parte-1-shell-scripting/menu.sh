#!/bin/bash
export SHOW_DEBUG=1    ## Comment this line to remove @DEBUG statements

###############################################################################
## ISCTE-IUL: Trabalho prático de Sistemas Operativos 2022/2023
##
## Aluno: Nº: 111568      Nome: João Oliveira
## Nome do Módulo: menu.sh
## Descrição/Explicação do Módulo: 
##
##          Este script faz a junção de todos os scripts anteriores, criando assim um ciclo while infinito que vai simular um menu exibindo as opções de escolha que levarão à execução de cada script e uma opcção 0 que
##      faz com que o script dê exit, sendo esta a única forma de encerrar o mesmo. Consoante a opcção escolhida, o script pedirá e lerá os inputs necessários para depois usar como argumentos quando chamar a execução do
##      script desejado. (echo -e permite a utilização de comandos especiais como \n que permite que dá im enter)
##
###############################################################################
while [ true ];do
    echo "Menu:"
    echo "1: Regista/Atualiza saldo utilizador"
    echo "2: Compra produto"
    echo "3: Reposição de stock"
    echo "4: Estatísticas"
    echo -e "0: Sair \n" #-e permite usar \n
    echo -n "Opção: "
    read opcao
    if [[ "$opcao" =~ ^[0-9]+$ ]] && [ "$opcao" -ge 0 ] && [ "$opcao" -le 4 ];then
        ./success 5.2.1 "opcao"
        if [ "$opcao" -eq 1 ];then
            echo ""
            echo "Regista/Atualiza saldo utilizador"
            echo -n "Indique o nome do utilizador: "
            read nome
            echo -n "Indique a senha do utilizador: "
            read senha
            echo -n "Para registar o utilizador, insira o NIF do utilizador: "
            read nif
            echo -n "Indique o saldo a adicionar ao utilizador: "
            read saldo
            if [ -n "$nif" ];then
                ./regista_utilizador.sh "$nome" "$senha" "$saldo" "$nif"
                ./success 5.2.2.1
            else
                ./regista_utilizador.sh "$nome" "$senha" "$saldo"
            fi
            echo ""
        fi
        if [ "$opcao" -eq 2 ];then
            echo ""
            ./compra.sh
            ./success 5.2.2.2
            echo ""
        fi
        if [ "$opcao" -eq 3 ];then
            echo ""
            ./refill.sh
            ./success 5.2.2.3
            echo ""
        fi
        if [ "$opcao" -eq 4 ];then
            echo ""
            echo "Estatísticas:"
            echo "1: Listar utilizadores que já fizeram compras"
            echo "2: Listar Listar os produtos mais vendidos"
            echo "3: Histograma de vendas"
            echo -e "0: Voltar ao menu principal \n"
            echo -n "Sub-Opção: "
            read subopcao
            echo ""
            if [ "$subopcao" -ge 0 ] && [ "$subopcao" -le 3 ];then
                if [ "$subopcao" -eq 0 ];then
                    ./success 5.2.2.4
                    echo ""
                fi
                if [ "$subopcao" -eq 1 ];then
                    ./stats.sh "listar"
                    ./success 5.2.2.4
                    echo ""
                fi
                if [ "$subopcao" -eq 2 ];then
                    echo ""
                    echo -n "Indique o número de produtos mais vendidos a listar: "
                    read num
                    ./stats.sh "popular" "$num"
                    ./success 5.2.2.4
                    echo ""
                fi
                if [ "$subopcao" -eq 3 ];then
                    ./stats.sh "histograma"
                    ./success 5.2.2.4
                    echo ""
                fi
            else
                ./error 5.2.2.4
                echo ""
            fi
        fi
        if [ "$opcao" -eq 0 ]; then
            ./success 5.2.1 "$opcao"
            exit 1
        fi
    else
        ./error 5.2.1 "$opcao"
        echo ""
    fi
done