const url = "https://fgizmatxxjskkdgrftwu.supabase.co";
const key = "sb_publishable_ptYIn72Vsi1-qFGJo4wV8Q_PO7Ii9WN";

const db = window.supabase.createClient(url, key);

const form = document.getElementById("registerForm");
const message = document.getElementById("message");

// Добавление пользователя
form.addEventListener("submit", async (event) => {
    event.preventDefault();

    const name = document.getElementById("name").value;
    const email = document.getElementById("email").value;

    const { error } = await db
        .from("users")
        .insert({ name, email });

    if (error) {
        message.textContent = "Ошибка: " + error.message;
    } else {
        message.textContent = "Пользователь добавлен!";
        form.reset();
        showUsers();
    }
});

// Получение списка пользователей
async function showUsers() {
    const { data, error } = await db
        .from("users")
        .select("*");

    if (error) {
        message.textContent = error.message;
        return;
    }

    const list = document.getElementById("users");
    list.innerHTML = "";

    data.forEach(person => {
        const item = document.createElement("li");
        item.textContent = person.name + " — " + person.email;
        list.appendChild(item);
    });
}

document.getElementById("loadUsers").onclick = showUsers;

showUsers();
// Авторизация через GitHub
const loginButton = document.getElementById("githubLogin");
const logoutButton = document.getElementById("logout");
const statusText = document.getElementById("authStatus");

loginButton.onclick = async () => {
    const { error } = await db.auth.signInWithOAuth({
        provider: "github",
        options: {
            redirectTo: "https://sasak1707.github.io/mobile-app/"
        }
    });

    if (error) {
        statusText.textContent = error.message;
    }
};

// Проверка состояния пользователя
db.auth.onAuthStateChange((event, session) => {
    if (session) {
        const user = session.user;

        statusText.textContent = "Вы вошли как: " +
            (user.user_metadata.user_name || user.email);

        loginButton.hidden = true;
        logoutButton.hidden = false;
    } else {
        statusText.textContent = "Вход не выполнен";
        loginButton.hidden = false;
        logoutButton.hidden = true;
    }
});

// Выход из аккаунта
logoutButton.onclick = async () => {
    await db.auth.signOut();
};
