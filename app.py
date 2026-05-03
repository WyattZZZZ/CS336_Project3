import logging
import pandas as pd
import gradio as gr

from connect import run_pipeline, setup_ilab

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  %(levelname)-8s  %(message)s",
    datefmt="%H:%M:%S",
)


# ---------------------------------------------------------------------------
# Handlers
# ---------------------------------------------------------------------------

def handle_login(netid: str, password: str):
    netid = netid.strip()
    password = password.strip()
    if not netid or not password:
        raise gr.Error("NetID and password are required.")
    try:
        setup_ilab(netid, password)
        return (
            gr.update(visible=False),
            gr.update(visible=True),
            netid,
            password,
            f"Connected as **{netid}**",
        )
    except Exception as e:
        raise gr.Error(f"Connection failed: {e}")


def handle_query(question: str, netid: str, password: str):
    if not netid:
        raise gr.Error("Not logged in.")
    if not question.strip():
        raise gr.Error("Please enter a question.")
    try:
        q, raw_sql, sql, df = run_pipeline(question, netid, password)
        return q, raw_sql, sql, df
    except Exception as e:
        raise gr.Error(str(e))


# ---------------------------------------------------------------------------
# UI
# ---------------------------------------------------------------------------

CSS = """
#login-panel { max-width: 480px; margin: 80px auto; }
#login-panel h1 { text-align: center; }
.status-bar { font-size: 0.85rem; opacity: 0.7; }
"""

with gr.Blocks(title="CS336 Text-to-SQL") as demo:

    netid_state = gr.State("")
    password_state = gr.State("")

    # ------------------------------------------------------------------
    # Login panel
    # ------------------------------------------------------------------
    with gr.Column(visible=True, elem_id="login-panel") as login_panel:
        gr.Markdown("# CS336 Text-to-SQL\nRutgers HMDA Mortgage Database")
        netid_box = gr.Textbox(label="NetID", placeholder="e.g. abc123")
        pw_box = gr.Textbox(label="Password", type="password")
        login_btn = gr.Button("Connect", variant="primary", size="lg")

    # ------------------------------------------------------------------
    # Main panel
    # ------------------------------------------------------------------
    with gr.Column(visible=False) as main_panel:

        with gr.Row(equal_height=True):
            gr.Markdown("## CS336 Text-to-SQL — HMDA Mortgage Database")
            status_md = gr.Markdown("", elem_classes=["status-bar"])

        question_input = gr.Textbox(
            label="Natural Language Query",
            placeholder="e.g. Which county has the highest total loan amount for refinancing?",
            lines=2,
        )
        submit_btn = gr.Button("Submit", variant="primary")

        gr.Markdown("### Pipeline Output")

        with gr.Row():
            q_box = gr.Textbox(
                label="Your Question",
                interactive=False,
                lines=3,
                scale=1,
            )
            raw_box = gr.Textbox(
                label="LLM Raw Response",
                interactive=False,
                lines=3,
                scale=1,
            )

        sql_box = gr.Code(
            label="Generated SQL",
            language="sql",
            interactive=False,
        )

        result_table = gr.Dataframe(
            label="Query Results",
            interactive=True,
            wrap=True,
        )

    # ------------------------------------------------------------------
    # Events
    # ------------------------------------------------------------------

    login_btn.click(
        handle_login,
        inputs=[netid_box, pw_box],
        outputs=[login_panel, main_panel, netid_state, password_state, status_md],
    )

    submit_btn.click(
        handle_query,
        inputs=[question_input, netid_state, password_state],
        outputs=[q_box, raw_box, sql_box, result_table],
    )

    question_input.submit(
        handle_query,
        inputs=[question_input, netid_state, password_state],
        outputs=[q_box, raw_box, sql_box, result_table],
    )


if __name__ == "__main__":
    demo.launch(theme=gr.themes.Soft(), css=CSS)
