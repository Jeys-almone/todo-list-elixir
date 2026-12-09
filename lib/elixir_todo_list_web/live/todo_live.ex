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
  def handle_event("delete", %{"id" => id}, socket) do
    task = Repo.get(Task, id)

    if task do
      Repo.delete(task)
    end

    socket =
      socket
      |> assign(tasks: Repo.all(Task))
      |> put_flash(:info, "Tarefa removida com sucesso!")

    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle_complete", %{"id" => id, "task" => task_params}, socket) do
    # 1. Busca a tarefa correspondente no banco
    task = Repo.get!(Task, id)

    # 2. Lê o novo estado do checkbox
    # (graças ao campo oculto, "completed" é sempre "true" ou "false")
    completed_status = task_params["completed"] == "true"

    # 3. Changeset de ATUALIZAÇÃO (parte da struct vinda do banco)
    changeset = Task.changeset(task, %{completed: completed_status})

    # 4. Atualiza o registro no banco
    Repo.update(changeset)

    # 5. Recarrega a lista para atualizar a UI
    socket = assign(socket, tasks: Repo.all(Task))
    {:noreply, socket}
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
          <li
            :for={task <- @tasks}
            id={"task-#{task.id}"}
            class="flex justify-between items-center p-2 border-b"
          >
            <% task_form = Task.changeset(task, %{}) |> to_form(id: "task-#{task.id}") %>
            <.form
              for={task_form}
              phx-change="toggle_complete"
              phx-value-id={task.id}
              class="flex-grow"
            >
              <div class="flex items-center space-x-4">
                <.input
                  type="checkbox"
                  field={task_form[:completed]}
                  class="flex-shrink-0"
                />
                <%!-- Um <label> separado para controle total do estilo --%>
                <label class={if task.completed, do: "line-through opacity-60", else: ""}>
                  {task.title}
                </label>
              </div>
            </.form>

            <.button
              type="button"
              phx-click="delete"
              phx-value-id={task.id}
              class="!p-2 !bg-red-600 hover:!bg-red-700 text-white font-bold rounded-full"
            >
              &times;
            </.button>
          </li>
        </ul>
      </div>
    </Layouts.app>
    """
  end
end
