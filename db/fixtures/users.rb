User.seed(:id,
          { id: 1, name: 'admin', password: 'admin', email: 'admin@otomail.jp', role: 'admin' },
          { id: 2, name: 'write', password: 'write', email: 'write@otomail.jp', role: 'write' },
          { id: 3, name: 'read',  password: 'read',  email: 'read@otomail.jp',  role: 'read' }
)