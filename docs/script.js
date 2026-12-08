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
