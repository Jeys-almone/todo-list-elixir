defmodule ElixirTodoListWeb.TodoLive do
  use ElixirTodoListWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    tasks = [
      %{id: 1, title: "Comprar leite", completed: false},
      %{id: 2, title: "Aprender LiveView", completed: true}
    ]

    socket = assign(socket, tasks: tasks, new_task_title: "")
    {:ok, socket}
  end

  @impl true
  def handle_event("update_form", %{"title" => new_title}, socket) do
    {:noreply, assign(socket, new_task_title: new_title)}
  end

  @impl true
  def handle_event("save_task", %{"title" => title}, socket) do
    if String.trim(title) != "" do
      new_task = %{id: System.unique_integer([:positive]), title: title, completed: false}

      socket =
        socket
        |> update(:tasks, fn tasks -> tasks ++ [new_task] end)
        |> assign(:new_task_title, "")

      {:noreply, socket}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="p-12 max-w-xl">
      <h1 class="text-3xl font-bold mb-6">Meu Todo List</h1>

      <form phx-submit="save_task" phx-change="update_form" class="flex gap-2 mb-6">
        <input type="text" name="title" value={@new_task_title}
               placeholder="O que precisa ser feito?" class="input input-bordered flex-1" />
        <button type="submit" class="btn btn-primary">Adicionar</button>
      </form>

      <ul id="task-list">
        <li :for={task <- @tasks} class={if task.completed, do: "line-through opacity-60"}>
          {task.title}
        </li>
      </ul>
    </div>
    """
  end
end