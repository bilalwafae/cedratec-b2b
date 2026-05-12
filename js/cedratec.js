// ============================================================
//  CEDRATEC B2B - Application Logic
// ============================================================

// ============================================================
//  USER MANAGEMENT
// ============================================================
const Auth = {
  getUser() { return JSON.parse(localStorage.getItem('cedratec_user') || 'null'); },
  login(email, password) {
    const users = this.getUsers();
    const user = users.find(u => u.email === email && u.password === password);
    if (!user) return null;
    // Vérifier si le compte est actif (par défaut actif si non défini)
    if (user.active === false) {
      return { error: 'Compte désactivé. Contactez l\'administrateur.' };
    }
    localStorage.setItem('cedratec_user', JSON.stringify(user));
    return user;
  },
  register(nom, email, password) {
    const users = this.getUsers();
    if (users.find(u => u.email === email)) return false;
    const user = { id: Date.now(), nom, email, password, role: 'client', createdAt: new Date().toISOString() };
    users.push(user);
    localStorage.setItem('cedratec_users', JSON.stringify(users));
    localStorage.setItem('cedratec_user', JSON.stringify(user));
    return user;
  },
  logout() { localStorage.removeItem('cedratec_user'); window.location.href = 'index.html'; },
  getUsers() {
    let users = JSON.parse(localStorage.getItem('cedratec_users') || '[]');
    // ensure admin always exists
    if (!users.find(u => u.email === 'admin@cedratec.ma')) {
      users.push({ id: 1, nom: 'Administrateur', email: 'admin@cedratec.ma', password: 'admin123', role: 'admin', createdAt: new Date().toISOString() });
      localStorage.setItem('cedratec_users', JSON.stringify(users));
    }
    return users;
  },
  isAdmin() { const u = this.getUser(); return u && u.role === 'admin'; },
  isClient() { const u = this.getUser(); return u && (u.role === 'client' || u.role === 'admin'); },
  updateNavbar() {
    const user = this.getUser();
    const navDevis = document.getElementById('nav-devis');
    const navAdmin = document.getElementById('nav-admin');
    const navCommandes = document.getElementById('nav-commandes');
    const navLogin = document.getElementById('nav-login');
    const navUser = document.getElementById('nav-user');
    const navUserName = document.getElementById('nav-user-name');
    if (user) {
      if (navLogin) navLogin.style.display = 'none';
      if (navUser) { navUser.style.display = 'block'; }
      if (navUserName) navUserName.textContent = user.nom;
      if (navDevis) navDevis.style.display = 'block';
      if (navCommandes) navCommandes.style.display = 'block';
      if (navAdmin && user.role === 'admin') navAdmin.style.display = 'block';
    } else {
      if (navLogin) navLogin.style.display = 'block';
      if (navUser) navUser.style.display = 'none';
      if (navDevis) navDevis.style.display = 'none';
      if (navCommandes) navCommandes.style.display = 'block'; // Toujours visible
      if (navAdmin) navAdmin.style.display = 'none';
    }
  }
};

// ============================================================
//  CART MANAGEMENT
// ============================================================
const Cart = {
  get() { return JSON.parse(localStorage.getItem('cedratec_cart') || '[]'); },
  add(produit, quantite = 1) {
    const cart = this.get();
    const existing = cart.find(i => i.id === produit.id);
    if (existing) { existing.quantite += quantite; } 
    else { cart.push({ ...produit, quantite }); }
    localStorage.setItem('cedratec_cart', JSON.stringify(cart));
    this.updateBadge();
    showToast(`${produit.nom} ajouté au panier`, 'success');
  },
  remove(id) {
    const cart = this.get().filter(i => i.id !== id);
    localStorage.setItem('cedratec_cart', JSON.stringify(cart));
    this.updateBadge();
  },
  clear() { localStorage.removeItem('cedratec_cart'); this.updateBadge(); },
  count() { return this.get().reduce((s, i) => s + i.quantite, 0); },
  updateBadge() {
    const badges = document.querySelectorAll('.cart-badge');
    badges.forEach(b => b.textContent = this.count());
  }
};

// ============================================================
//  ORDER MANAGEMENT
// ============================================================
const Orders = {
  getAll() { return JSON.parse(localStorage.getItem('cedratec_orders') || '[]'); },
  getUserOrders(userId) { return this.getAll().filter(o => o.userId === userId); },
  create(items, userData) {
    const orders = this.getAll();
    const order = {
      id: 'CMD-' + Date.now(),
      userId: userData.id,
      userName: userData.nom,
      userEmail: userData.email,
      items,
      statut: 'En attente',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };
    orders.push(order);
    localStorage.setItem('cedratec_orders', JSON.stringify(orders));
    return order;
  },
  updateStatus(id, statut) {
    const orders = this.getAll();
    const order = orders.find(o => o.id === id);
    if (order) { order.statut = statut; order.updatedAt = new Date().toISOString(); }
    localStorage.setItem('cedratec_orders', JSON.stringify(orders));
  }
};

// ============================================================
//  QUOTE (DEVIS) MANAGEMENT
// ============================================================
const Devis = {
  getAll() { return JSON.parse(localStorage.getItem('cedratec_devis') || '[]'); },
  getUserDevis(userId) { return this.getAll().filter(d => d.userId === userId); },
  create(produits, message, userData) {
    const devis = this.getAll();
    const d = {
      id: 'DEV-' + Date.now(),
      userId: userData ? userData.id : null,
      userName: userData ? userData.nom : 'Visiteur',
      userEmail: userData ? userData.email : '',
      produits,
      message,
      statut: 'En attente',
      reponse: '',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };
    devis.push(d);
    localStorage.setItem('cedratec_devis', JSON.stringify(devis));
    return d;
  },
  updateStatus(id, statut, reponse = '') {
    const devis = this.getAll();
    const d = devis.find(d => d.id === id);
    if (d) { d.statut = statut; d.reponse = reponse; d.updatedAt = new Date().toISOString(); }
    localStorage.setItem('cedratec_devis', JSON.stringify(devis));
  }
};

// ============================================================
//  SEARCH & FILTER
// ============================================================
const Search = {
  filter(produits, query = '', categorieId = null, disponible = null) {
    let results = [...produits];
    if (categorieId) results = results.filter(p => p.categorie_id === parseInt(categorieId));
    if (query) {
      const q = query.toLowerCase();
      results = results.filter(p =>
        p.nom.toLowerCase().includes(q) ||
        p.description.toLowerCase().includes(q) ||
        p.caracteristiques.toLowerCase().includes(q)
      );
    }
    if (disponible !== null) results = results.filter(p => p.disponible === disponible);
    return results;
  }
};

// ============================================================
//  UI HELPERS
// ============================================================
function showToast(message, type = 'info') {
  const container = document.getElementById('toast-container') || createToastContainer();
  const toast = document.createElement('div');
  toast.className = `cedratec-toast toast-${type}`;
  toast.innerHTML = `<i class="fas fa-${type === 'success' ? 'check-circle' : type === 'error' ? 'times-circle' : 'info-circle'}"></i> ${message}`;
  container.appendChild(toast);
  setTimeout(() => toast.classList.add('show'), 10);
  setTimeout(() => { toast.classList.remove('show'); setTimeout(() => toast.remove(), 300); }, 3000);
}

function createToastContainer() {
  const div = document.createElement('div');
  div.id = 'toast-container';
  document.body.appendChild(div);
  return div;
}

function formatDate(iso) {
  return new Date(iso).toLocaleDateString('fr-MA', { day: '2-digit', month: '2-digit', year: 'numeric' });
}

function getStatusBadge(statut) {
  const map = {
    'En attente': 'warning',
    'Accepté': 'success',
    'Refusé': 'danger',
    'Livré': 'info',
    'Confirmé': 'primary',
    'Annulé': 'secondary'
  };
  return `<span class="badge badge-${map[statut] || 'secondary'}">${statut}</span>`;
}

// ============================================================
//  PRODUCT CARD GENERATOR
// ============================================================
function renderProductCard(produit, mini = false) {
  const imgPath = getImagePath(produit.categorie_id, produit.image);
  const cat = CEDRATEC_CATEGORIES.find(c => c.id === produit.categorie_id);
  
  return `
    <div class="col-lg-${mini ? '4' : '3'} col-md-6 col-sm-6 pb-1">
      <div class="product-item bg-light mb-4 cedratec-product-card">
        <div class="product-img position-relative overflow-hidden">
          <img class="img-fluid w-100" src="${imgPath}" alt="${produit.nom}" 
               onerror="this.src='img/product-placeholder.jpg'" style="height:200px;object-fit:cover;">
          <div class="product-action">
            <a class="btn btn-outline-primary btn-square" href="produit.html?id=${produit.id}" title="Voir détails">
              <i class="fa fa-eye"></i>
            </a>
            <a class="btn btn-outline-success btn-square" href="#" onclick="requestDevis(${produit.id})" title="Demander un devis">
              <i class="fa fa-file-invoice"></i>
            </a>
            <a class="btn btn-outline-dark btn-square" href="#" onclick="addToCart(${produit.id})" title="Ajouter au panier">
              <i class="fa fa-shopping-cart"></i>
            </a>
          </div>
          ${cat ? `<span class="cat-badge">${cat.nom}</span>` : ''}
        </div>
        <div class="text-center py-3 px-2">
          <a class="h6 text-decoration-none product-title" href="produit.html?id=${produit.id}">${produit.nom}</a>
          <div class="d-flex align-items-center justify-content-center mt-2 mb-2">
            <span class="price-badge"><i class="fas fa-tag mr-1"></i>${produit.prix}</span>
          </div>
          <div class="product-card-actions">
            <a href="produit.html?id=${produit.id}" class="btn btn-sm btn-outline-primary mr-1">
              <i class="fa fa-eye mr-1"></i>Détails
            </a>
            <a href="#" class="btn btn-sm btn-primary" onclick="requestDevis(${produit.id}); return false;">
              <i class="fa fa-file-invoice mr-1"></i>Devis
            </a>
          </div>
        </div>
      </div>
    </div>
  `;
}

// ============================================================
//  GLOBAL ACTION HANDLERS
// ============================================================
function addToCart(produitId) {
  const user = Auth.getUser();
  if (!user) {
    showToast('Connectez-vous pour commander', 'error');
    setTimeout(() => window.location.href = 'auth.html', 1500);
    return false;
  }
  const produit = getProduitById(parseInt(produitId));
  if (produit) Cart.add(produit);
  return false;
}

function requestDevis(produitId) {
  const produit = getProduitById(parseInt(produitId));
  if (produit) {
    sessionStorage.setItem('devis_produit', JSON.stringify(produit));
    window.location.href = 'devis.html?produit=' + produitId;
  }
  return false;
}

// ============================================================
//  INIT
// ============================================================
document.addEventListener('DOMContentLoaded', function() {
  Auth.updateNavbar();
  Cart.updateBadge();
  
  // Smooth scroll to top button
  const backToTop = document.querySelector('.back-to-top');
  if (backToTop) {
    window.addEventListener('scroll', () => {
      backToTop.style.display = window.scrollY > 300 ? 'flex' : 'none';
    });
    backToTop.addEventListener('click', (e) => {
      e.preventDefault();
      window.scrollTo({ top: 0, behavior: 'smooth' });
    });
  }

  // Search bar
  const searchForms = document.querySelectorAll('.cedratec-search-form');
  searchForms.forEach(form => {
    form.addEventListener('submit', (e) => {
      e.preventDefault();
      const q = form.querySelector('input').value.trim();
      if (q) window.location.href = `catalogue.html?search=${encodeURIComponent(q)}`;
    });
  });
});
