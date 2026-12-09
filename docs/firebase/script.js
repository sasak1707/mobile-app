import { initializeApp } from "https://www.gstatic.com/firebasejs/13.4.0/firebase-app.js";

import {
    getAuth,
    GithubAuthProvider,
    signInWithPopup,
    signOut,
    onAuthStateChanged
} from "https://www.gstatic.com/firebasejs/13.4.0/firebase-auth.js";

import {
    getFirestore,
    collection,
    addDoc,
    getDocs
} from "https://www.gstatic.com/firebasejs/13.4.0/firebase-firestore.js";

const firebaseConfig = {
    apiKey: "AIzaSyAmfkwhQIm8sh1Xf1g664Ts11CKxq9KyGc",
    authDomain: "sasak-mobile-v2.firebaseapp.com",
    projectId: "sasak-mobile-v2",
    storageBucket: "sasak-mobile-v2.firebasestorage.app",
    messagingSenderId: "531938329565",
    appId: "1:531938329565:web:2a44a66202b956ab332c34",
    measurementId: "G-CYEDKMDFLZ"
};

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);
const auth = getAuth(app);
const provider = new GithubAuthProvider();

const status = document.getElementById("authStatus");
const message = document.getElementById("message");

// Авторизация через GitHub
document.getElementById("githubLogin").onclick = async () => {
    try {
        await signInWithPopup(auth, provider);
    } catch (error) {
        status.textContent = error.message;
    }
};

// Выход из аккаунта
document.getElementById("logout").onclick = async () => {
    await signOut(auth);
};

// Проверка авторизации
onAuthStateChanged(auth, (user) => {
    document.getElementById("githubLogin").hidden = !!user;
    document.getElementById("logout").hidden = !user;
    document.getElementById("registerButton").disabled = !user;
    document.getElementById("loadUsers").disabled = !user;

    if (user) {
        status.textContent = "Вы вошли как: " +
            (user.displayName || user.email || user.uid);
        showUsers();
    } else {
        status.textContent = "Вход не выполнен";
        document.getElementById("users").innerHTML = "";
    }
});

// Добавление пользователя
document.getElementById("registerForm").onsubmit = async (event) => {
    event.preventDefault();

    const name = document.getElementById("name").value;
    const email = document.getElementById("email").value;

    try {
        await addDoc(collection(db, "users"), {
            name,
            email
        });

        message.textContent = "Пользователь добавлен!";
        event.target.reset();
        showUsers();
    } catch (error) {
        message.textContent = error.message;
    }
};

// Получение списка пользователей
async function showUsers() {
    try {
        const result = await getDocs(collection(db, "users"));
        const list = document.getElementById("users");

        list.innerHTML = "";

        result.forEach(documentItem => {
            const person = documentItem.data();
            const item = document.createElement("li");

            item.textContent = person.name + " — " + person.email;
            list.appendChild(item);
        });
    } catch (error) {
        message.textContent = error.message;
    }
}

document.getElementById("loadUsers").onclick = showUsers;
