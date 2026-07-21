#!/bin/bash
export SHOW_DEBUG=1    ## Comment this line to remove @DEBUG statements

###############################################################################
## ISCTE-IUL: Trabalho prático de Sistemas Operativos 2022/2023
##
## Aluno: Nº: 111568  	   Nome: João Oliveira
## Nome do Módulo: regista_utilizador.sh
## Descrição/Explicação do Módulo:
##		Primeiramente o script verifica se os argumentos passados são maiores ou iguais que 3 e menores ou iguais que 4, caso não sejam dá erro e termina. De seguida dá cat no /etc/passwd seguido de um cut
##		que delimita a informação em colunas delimitadas por ':', mostrando apenas a coluna 5 (nomes dos alunos de SO), por fim dá grep no nome passado seguido de 3 virgulas (forma como os nomes estão em /etc/passwd).
##		caso o comando anterior encontre algum nome dá sucesso, caso contrário dá error e termina. Depois verifica se todos os caracteres do terceiro argumento se aproximam de um digito [0-9], visto que este corresponde
##		ao saldo a ser adcionado ao utilizador passado, no caso de não se aproximar dá erro e termina. Após isso, verifica se foram passados 3 ou 4 argumentos. Se foram passados 3 dá sucesso, caso contrário verifica se 
##		todos os caracteres do quarto argumento se aproximam de um digito e ainda se este tem um comprimento de 9 (nif) dando sucesso, ou error caso o argumento não respeite as condicoes atras descritas.O script verifica 
##		ainda se o ficheiro utilizadores.txt existe, caso este não exista dá error e cria o ficheiro, se ocorrer algum erro na criacao do ficheiro dá erro e termina.
##		
##		Após estas verificações iniciais, o script dá grep (-q para não ser mostrada informação na consola) ao nome passado no ficheiro utilizadores.txt de forma a verificar se o utilizador já existe. 
##			Se o comando for bem sucedido dá grep ao nome seguido de um cut da terceira coluna guardando essa informação (corresponde a senha do utilizador) numa variável, que será usada como método de comparação com o 
##				segundo argumento passado. Caso este não seja igual a variável o script dá erro e termina, caso contrário dá sucesso. De seguida dá grep ao nome e cut da sexta coluna, de forma a ir buscar o saldo atual do
##				utilizador. Depois adciona a esse valor o terceiro argumento. Por fim dá grep no nome e cut na primeira coluna de forma a obter o id do utilizador, permitindo assim ter todas as informações necessárias
##				para utilizar o comand sed -i, sendo o -i utilizado para em vez de escrever a saida na consola, escrever num ficheiro, dando sucesso caso o último comando tenha sido executado corretamente, ou erro caso
##				tenha ocorrido algum problema na escrita no ficheiro terminando o script.
##			Se o comando não for bem sucessido dá erro e adciona a informação do comando cat utilizadores.txt | wc -l (comando que conta o número de linhas no ficheiro em questão) a uma variável. Se esta for
##				igual a 0, ou seja, se o ficheiro estiver vazio dá erro e define-a como 1, caso contrário dá sucesso e adciona 1 ao valor já contido na nesta. Após isso substitui qualquer letra maiúscula
##				por uma minúscula usando o comando tr "A-Z" 'a-z' <<< "$1", sendo esta ultima parte do comando a especificacao de qual informação será usada. De seguida guarda a informação do número de nomes, do
##				primeiro nome e do último nome em 3 variáveis. Verifica se o número de nomes e superior a 1, se for cria uma variável com o primeiro e último nome separdos por um ponto seguidos de @kiosk-iul.pt.
##				Por fim usa o comando echo "$Id_Utilizador:$1:$2:$email:$4:$3" >> utilizadores.txt para escrever toda a informação necessária no ficheiro utilizadores.txt.
##
##				No final da sua execucao o script verifica ainda se o ficheiro saldos-ordenados.txt não existe, criando-o caso este não exista, e utiliza o comando 
##				sort -t ':' -k 6 -Vr utilizadores.txt -o saldos-ordenados.txt (-t ':' o separador de colunas; -k 6 a coluna a utilizar; -Vr organiza os números encontrados no texto de forma decrescente;
##				-o saldos-ordenados.txt para escrever o resultado dá ordenação no ficheiro desejado) para escrever nesse ficheiro a informação encontrada em utilizadores.txt de forma ordenada consoante a sexta coluna

##
###############################################################################

#1.1

#1.1.1

if [ $# -ge 3 ] && [ $# -le 4 ]; then 
	./success 1.1.1
else
	./error 1.1.1
	exit 1
fi

#1.1.2

if [ "$(cat /etc/passwd | cut -d ':' -f5 | grep "^$1,,,$")" ]; then
	./success 1.1.2
else
	./error 1.1.2
	exit 1
fi

#1.1.3

if [[ "$3" =~ ^[0-9]+$ ]];then 
	./success 1.1.3
else
	./error 1.1.3
	exit 1
fi

#1.1.4

if [ $# -eq 4 ] && [[ $4 =~ ^[0-9] ]] && [ ${#4} -eq 9 ];then
	./success 1.1.4
elif [ $# -eq 3 ];then
	./success 1.1.4
else
	./error 1.1.4
	exit 1
fi


#1.2

#1.2.1 - 1.2.2

if [ -f utilizadores.txt ];then
	./success 1.2.1
else
	./error 1.2.1
	touch utilizadores.txt
	if [ $? -eq 0 ];then
		./success 1.2.2
	else
		./error 1.2.2
		exit 1
	fi
fi

#1.2.3 - 1.3.2

if grep -q "$1" utilizadores.txt; then
	./success 1.2.3
	Senha=$(grep "$1" utilizadores.txt | cut -d ":" -f3) 
	if [ "$2" == "$Senha" ];then
		./success 1.3.1
		Saldo_atual=$(grep "$1" utilizadores.txt | cut -d ':' -f6)
		Novo_saldo=$(($Saldo_atual + $3))
		id=$(grep "$1" utilizadores.txt | cut -d ':' -f1)
		sed -i "${id}s/$Saldo_atual/$Novo_saldo/" utilizadores.txt
		if [ $? -eq 0 ];then
			./success 1.3.2 "$Novo_saldo"
		else
			./error 1.3.2
		fi
	else
		./error 1.3.1
		exit 1
	fi
else
	./error 1.2.3
	if [ $# -eq 4 ];then 
		./success 1.2.4
		Id_Utilizador=$( cat utilizadores.txt | wc -l )
		if [ $Id_Utilizador -eq 0 ];then
			./error 1.2.5
			Id_Utilizador=1
		else
			Id_Utilizador=$(($Id_Utilizador + 1))
			./success 1.2.5 $Id_Utilizador
		fi
		email=$(tr "A-Z" "a-z" <<< "$1")
		num_nomes=$(wc -w <<< $email)
		primeiro_nome=$(echo "$email" | cut -d ' ' -f1)
		ultimo_nome=$(echo "$email" | cut -d ' ' -f$num_nomes)
		if [ $num_nomes -gt 1 ];then
			email="$primeiro_nome.$ultimo_nome@kiosk-iul.pt"
			./success 1.2.6 "$email"
			echo "$Id_Utilizador:$1:$2:$email:$4:$3" >> utilizadores.txt
			if [ $? -eq 0 ];then
				./success 1.2.7 "$Id_Utilizador:$1:$2:$email:$4:$3"
			else
				./error 1.2.7
			fi
		else
			./error 1.2.6
			exit 1
		fi
	else
		./error 1.2.4
		exit 1
	fi
fi

#1.4

#1.4.1
if [ ! -f saldos-ordenados.txt ];then
	touch saldos-ordenados.txt
fi
sort -t ':' -k 6 -Vr utilizadores.txt -o saldos-ordenados.txt #-t e utilizado para mudar o separador de campos, descobri-o ao fazer sort --help
if [ $? -eq 1 ];then
	./error 1.4.1
	exit 1
else
	./success 1.4.1
fi