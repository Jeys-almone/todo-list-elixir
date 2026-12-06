defmodule ElixirTodoListWeb.TodoLive do
  use ElixirTodoListWeb, :live_view

  alias ElixirTodoList.Repo
  alias ElixirTodoList.Task

  @impl true
  def mount(_params, _session, socket) do
    tasks = Repo.all(Task)
    changeset = Task.changeset(%Task{}, %{})

    socket = assign(socket, tasks: tasks, form: to_form(changeset))
    {:ok, socket}
  end

  @impl true
  def handle_event("save_task", %{"task" => task_params}, socket) do
    changeset = Task.changeset(%Task{}, task_params)

    case Repo.insert(changeset) do
      {:ok, _task} ->
        socket =
          socket
          |> assign(tasks: Repo.all(Task))
          |> assign(form: to_form(Task.changeset(%Task{}, %{})))
          |> put_flash(:info, "Tarefa salva com sucesso!")

        {:noreply, socket}

      {:error, failed_changeset} ->
        {:noreply, assign(socket, form: to_form(failed_changeset))}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="max-w-xl">
        <h1 class="text-3xl font-bold mb-6">Meu Todo List</h1>

        <.form for={@form} id="task-form" phx-submit="save_task">
          <.input
            field={@form[:title]}
            type="text"
            label="Nova Tarefa"
            placeholder="O que precisa ser feito?"
          />
          <.button variant="primary" phx-disable-with="Salvando...">Adicionar Tarefa</.button>
        </.form>

        <ul id="task-list" class="mt-6">
          <li :for={task <- @tasks} id={"task-#{task.id}"}
              class={if task.completed, do: "line-through opacity-60"}>
            {task.title}
          </li>
        </ul>
      </div>
    </Layouts.app>
    """
  end
end