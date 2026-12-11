what this program will do:

FIM to monitor file integrety in windows,


- this is a cybersecurity tool focused on notifying a user if their system has been compromised 
- cli first then maybe we integrate a web version 
- notify user of any suspisious events within a selected folder
- notify user if a file has been modified (using hashing)
- scan executable files and check for unnessary permissions
- check known folders like users startup folders, C:\Windows\System32\drivers\etc\hosts (classic DNS hijacking target)
- real-time watching
- I'd like to start small cli scanner then add real-time watching, regex ignore-lists (to filter noisy .log files), and tamper-protection for the baseline database itself.
