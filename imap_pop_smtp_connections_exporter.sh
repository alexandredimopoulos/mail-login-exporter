#!/usr/bin/bash

mapfile -t domaines < <(doveadm user '*@*' | cut -d'@' -f2 | sort -u)

last5minutes=$(awk -v d="$(LC_ALL=C date -d '5 minutes ago' '+%b %e %H:%M:%S')" '$0 >= d' /var/log/mail.log)

#LOOKING UP IMAP/POP3 CONNECTIONS FOR EACH DOMAIN

: > /var/lib/node_exporter/textfile_collector/mailalerts.prom
for item in "${domaines[@]}" ; do
connexions=$(grep -hE '(imap|pop3)-login: Login: user=' <<< "$last5minutes" \
		| sed -n 's/.*Login: user=<\([^>]*\)>.*/\1/p' \
		| grep "$item" \
		| wc -l)
	echo "mail_connexions_POPIMAP_5m{item=\"$item\"} $connexions" >> /var/lib/node_exporter/textfile_collector/mailalerts.prom
done

#LOOKING UP SMTP CONNECTIONS FOR EACH DOMAIN

for item in "${domaines[@]}" ; do
connexions=$(grep -hE 'sasl_username=' <<< "$last5minutes" \
		| sed -n 's/.*sasl_username=\([^, ]*\).*/\1/p' \
		| grep "$item" \
		| wc -l)
	echo "mail_connexions_SMTP_5m{item=\"$item\"} $connexions" >> /var/lib/node_exporter/textfile_collector/mailalerts.prom
done
