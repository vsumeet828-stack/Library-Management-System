USE library_ms;
UPDATE users SET password = '$2a$12$txd0TNjmTqafbgLCX8VFe.C9Rxmdav1yZE3HakUJ2YIMTlEsf1ykq' WHERE email = 'superadmin@library.com';
UPDATE users SET password = '$2a$12$0aDpmkV/MhCdEeU9BuNvuu/CBKjA0BFoflVjSxEs.zLTr.FW1yMQC' WHERE email = 'admin@library.com';
